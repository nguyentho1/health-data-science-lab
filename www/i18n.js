// Static interface labels. Data, inputs and reactive values are never replaced.
(function(){
 const dict={
 "method":"Phương pháp", "valid":"Hợp lệ", "failed":"Thất bại", "bias":"Độ chệch", "empirical_SE":"SE thực nghiệm", "mean_model_SE":"SE mô hình trung bình", "coverage":"Độ bao phủ", "MCSE_coverage":"MCSE độ bao phủ", "MCSE_bias":"MCSE độ chệch",
 "Observed mean":"Trung bình quan sát", "Oracle bias correction":"Hiệu chỉnh oracle", "Crude":"Chưa điều chỉnh", "Adjusted C":"Điều chỉnh C", "Adjusted collider K":"Điều chỉnh collider K", "Complete case":"Phân tích ca đầy đủ", "MAR standardization":"Chuẩn hóa MAR", "Oracle full data":"Oracle toàn bộ dữ liệu",
 "Search:":"Tìm kiếm:", "Previous":"Trước", "Next":"Tiếp",
 "Laboratory":"Phòng thí nghiệm", "Sample size":"Cỡ mẫu",
 "Bias mechanism strength":"Cường độ cơ chế sai lệch", "Missingness mechanism":"Cơ chế dữ liệu thiếu",
 "Random seed":"Hạt giống ngẫu nhiên (seed)", "Monte Carlo replications":"Số lần lặp Monte Carlo",
 "Run Monte Carlo":"Chạy Monte Carlo", "Teaching mode":"Chế độ giảng dạy",
 "Overview & DAG":"Tổng quan & DAG", "Data explorer":"Khám phá dữ liệu",
 "Monte Carlo":"Monte Carlo", "Reproducible R":"Mã R tái lập", "Teaching notes":"Ghi chú giảng dạy",
 "Structural DAG":"Sơ đồ DAG", "Single experiment: estimate and 95% Wald CI":"Một mẫu: ước lượng và KTC Wald 95%",
 "Estimates":"Các ước lượng", "Synthetic data":"Dữ liệu mô phỏng",
 "Download synthetic data":"Tải dữ liệu mô phỏng", "Sampling distributions":"Phân phối lấy mẫu",
 "Download simulation results":"Tải kết quả mô phỏng", "Full screen":"Toàn màn hình",
 "Current experiment":"Thí nghiệm hiện tại", "Monte Carlo snapshot":"Cấu hình Monte Carlo đã lưu",
 "Current settings reproduce the single experiment. Monte Carlo code uses the captured settings from the most recent run.":"Cấu hình hiện tại tái lập một mẫu. Mã Monte Carlo sử dụng cấu hình được lưu từ lần chạy gần nhất.",
 "Synthetic data only. Single experiment updates automatically. Monte Carlo uses a snapshot of settings.":"Chỉ sử dụng dữ liệu mô phỏng. Một mẫu cập nhật tự động; Monte Carlo dùng cấu hình đã lưu khi chạy.",
 "DAGs are assumed structural models, not learned from data. Confidence intervals are asymptotic; oracle estimators are teaching benchmarks, not feasible estimators in real data.":"DAG là mô hình cấu trúc giả định, không được học từ dữ liệu. Khoảng tin cậy dựa trên xấp xỉ tiệm cận; oracle chỉ là mốc giảng dạy và không khả thi với dữ liệu thực."
 };
 const originals=new WeakMap();
 function translate(root) {
  const lang=document.getElementById("language")?.value || "en";
  const walker=document.createTreeWalker(root,NodeFilter.SHOW_TEXT);
  const nodes=[]; while(walker.nextNode()) nodes.push(walker.currentNode);
  for (const n of nodes) {
   if(!n.parentElement || n.parentElement.closest("script,style,textarea,pre,option")) continue;
   const current=n.nodeValue, trimmed=current.trim();
   let original=originals.get(n);
   if(!original || (trimmed!==original && trimmed!==dict[original])) {
     if(!Object.prototype.hasOwnProperty.call(dict,trimmed)) continue;
     original=trimmed; originals.set(n,original);
   }
   const replacement=lang==="vi" ? dict[original] : original;
   const next=current.replace(trimmed,replacement);
   if(next!==current) n.nodeValue=next;
  }
 }
 let scheduled=false;
 function schedule(){if(scheduled)return;scheduled=true;requestAnimationFrame(()=>{scheduled=false;translate(document.body)})}
 document.addEventListener("change",e=>{if(e.target.id==="language")schedule()});
 document.addEventListener("DOMContentLoaded",()=>{schedule();new MutationObserver(schedule).observe(document.body,{subtree:true,childList:true,characterData:true})});
})();
