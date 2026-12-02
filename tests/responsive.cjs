const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({headless:true});
  for (const [name,width,height] of [['desktop',1440,900],['laptop',1280,800],['tablet',768,1024]]) {
    const page=await browser.newPage({viewport:{width,height}});
    const errors=[];
    page.on('pageerror',error=>errors.push(error.message));
    await page.goto('http://127.0.0.1:3838/',{waitUntil:'networkidle',timeout:60000});
    try { await page.locator('#dag img').waitFor({timeout:60000}); } catch (error) { console.error('PAGE:', (await page.locator('body').innerText()).slice(0,8000)); throw error; }
    await page.locator('#effects img').waitFor({timeout:60000});
    for (const id of ['dag','effects']) {
      const plot = page.locator('#'+id);
      const box = await plot.boundingBox();
      if (!box || box.height < 250 || box.width < 250) throw Error(name+': '+id+' has collapsed dimensions');
      const details = await plot.evaluate(el => {
        const image = el.querySelector('img');
        const parent = el.closest('.hdsl-chart');
        const r = el.getBoundingClientRect(), c = parent.getBoundingClientRect();
        return {loaded: image && image.complete && image.naturalWidth > 0, plotTop:r.top, plotBottom:r.bottom, cardBottom:c.bottom};
      });
      if (!details.loaded || details.plotBottom > details.cardBottom + 2) throw Error(name+': '+id+' image unavailable or clipped');
    }
    const dag = await page.locator('#dag').boundingBox(), effects = await page.locator('#effects').boundingBox();
    if (effects.y < dag.y + dag.height - 2) throw Error(name+': overview charts are not stacked vertically');
    await page.screenshot({path:'screenshots/'+name+'.png',fullPage:true});
    const overflow=await page.evaluate(()=>document.documentElement.scrollWidth>window.innerWidth+2);
    if(overflow) throw Error(name+': page overflows viewport');
    if(errors.length) throw Error(name+': '+errors.join('; '));
    await page.locator('#language').selectOption('vi');
    await page.getByText('Phòng thí nghiệm',{exact:true}).waitFor({state:'visible',timeout:30000});
    await page.locator('.card-header').filter({hasText:'Sơ đồ DAG'}).first().waitFor({state:'visible',timeout:30000});
    await page.locator('#language').selectOption('en');
    await page.getByText('Laboratory',{exact:true}).waitFor({state:'visible',timeout:30000});
    await page.getByRole('button',{name:'Teaching mode'}).click();
    if(!await page.locator('body.teaching-mode').count()) throw Error('Teaching mode did not activate');
    if (name === 'desktop') {
      await page.getByRole('button',{name:'Full screen'}).first().click();
      await page.waitForFunction(() => !!document.fullscreenElement);
      await page.getByRole('button',{name:'Full screen'}).first().click();
      await page.waitForFunction(() => !document.fullscreenElement);
      const headers = await page.locator('#estimates th').allTextContents();
      if (!headers.some(x => x.includes('single_sample_error'))) throw Error('Estimation error header missing');
      await page.evaluate(() => Shiny.setInputValue('B', 50, {priority:'event'}));
      await page.getByRole('tab',{name:'Monte Carlo'}).click();
      await page.locator('#run').click();
      await page.locator('#metrics table:visible').first().waitFor({state:'visible', timeout:120000});
      const metricHeaders = await page.locator('#metrics th').allTextContents();
      if (!metricHeaders.some(x => x.toLowerCase().includes('bias'))) throw Error('Monte Carlo bias header missing');
      if (!await page.locator('#mcPlot img').isVisible()) throw Error('Monte Carlo plot missing');
      const mcCodeBefore = await page.locator('#mcSettings').innerText();
      await page.locator('#language').selectOption('vi');
      try { await page.locator('#metrics th:visible').filter({hasText:'Độ bao phủ'}).first().waitFor({state:'visible',timeout:30000}); } catch(e) { console.error('METRICS:', await page.locator('#metrics').innerText()); console.error('MC INSIGHT:', await page.locator('#mcInsight').innerText()); throw e; }
      await page.locator('#language').selectOption('en');
      await page.waitForFunction(before => document.querySelector('#mcSettings')?.textContent === before, mcCodeBefore, {timeout:30000});
    }
    if (errors.length) throw Error(name+': '+errors.join('; '));
    await page.close();
  }
  await browser.close();
})().catch(e=>{console.error(e);process.exit(1)});
