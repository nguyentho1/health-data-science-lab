const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({headless:true});
  for (const [name,width,height] of [['desktop',1440,900],['laptop',1280,800],['tablet',768,1024]]) {
    const page=await browser.newPage({viewport:{width,height}});
    const errors=[];
    page.on('pageerror',error=>errors.push(error.message));
    await page.goto('http://127.0.0.1:3838/',{waitUntil:'networkidle',timeout:60000});
    try { await page.locator('#dag img').waitFor({timeout:60000}); } catch (error) { console.error('PAGE:', (await page.locator('body').innerText()).slice(0,8000)); throw error; }
    await page.screenshot({path:'screenshots/'+name+'.png',fullPage:true});
    const overflow=await page.evaluate(()=>document.documentElement.scrollWidth>window.innerWidth+2);
    if(overflow) throw Error(name+': page overflows viewport');
    if(errors.length) throw Error(name+': '+errors.join('; '));
    await page.getByRole('button',{name:'Teaching mode'}).click();
    if(!await page.locator('body.teaching-mode').count()) throw Error('Teaching mode did not activate');
    await page.close();
  }
  await browser.close();
})().catch(e=>{console.error(e);process.exit(1)});
