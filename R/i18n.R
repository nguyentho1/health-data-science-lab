# Text translations used only for presentation; the simulation engine stays unchanged.
lab_names <- function(lang) if (lang == "vi") c(
  "Dữ liệu lớn và sai lệch hệ thống", "Nhiễu (confounding)",
  "Sai lệch do collider", "Dữ liệu thiếu (MCAR / MAR / MNAR)") else scenarios
method_names <- function(x, lang) {
  if (lang != "vi") return(x)
  d <- c("Observed mean"="Trung bình quan sát", "Oracle bias correction"="Hiệu chỉnh oracle",
    "Crude"="Chưa điều chỉnh", "Adjusted C"="Điều chỉnh C",
    "Adjusted collider K"="Điều chỉnh collider K", "Complete case"="Phân tích ca đầy đủ",
    "MAR standardization"="Chuẩn hóa MAR", "Oracle full data"="Oracle toàn bộ dữ liệu")
  out <- unname(d[x]); out[is.na(out)] <- x[is.na(out)]; out
}
txt <- function(lang, en, vi) if (identical(lang, "vi")) vi else en
i18n_path <- function(m, mechanism, lang) {
  if (lang != "vi") return(scenario_path(m, mechanism))
  switch(as.character(m),
    "1"="T và sai lệch hệ thống B cùng ảnh hưởng đến phép đo Y. Hiệu chỉnh oracle sử dụng sai lệch đã biết.",
    "2"="A <- C -> Y là đường cửa sau (backdoor). Trong mô hình này, điều chỉnh C chặn đường đó; A -> Y là đường nhân quả.",
    "3"="A -> K <- U -> Y bị chặn cho đến khi điều kiện hóa collider K. Điều chỉnh K có thể mở đường không nhân quả.",
    "4"=switch(mechanism, MCAR="Trong mô hình, R độc lập với C và Y.",
      MAR="C -> Y và C -> R: khả năng quan sát phụ thuộc C; chuẩn hóa hồi quy giả định mô hình được chỉ định đúng.",
      MNAR="Y -> R: khả năng quan sát phụ thuộc kết cục. Chuẩn hóa MAR không nhất thiết loại bỏ sai lệch chọn mẫu."))
}
i18n_single <- function(fits,target,m,lang) {
  if(lang != "vi") return(single_insight(fits,target,m))
  x <- fits[1,]
  sprintf("Trong mẫu này, %s = %.3f và giá trị đích quần thể = %.3f; sai số ước lượng của một mẫu là %+.3f. Đây không phải độ chệch thực nghiệm Monte Carlo. %s",
    method_names(x$method,lang),x$est,target,x$est-target,c(
      "Tăng cỡ mẫu không loại bỏ sai số đo lường hệ thống.",
      "So sánh ước lượng chưa điều chỉnh và đã điều chỉnh để khảo sát yếu tố gây nhiễu.",
      "So sánh ước lượng chưa điều chỉnh và đã điều chỉnh collider.",
      "So sánh ca đầy đủ, chuẩn hóa và oracle.")[m])
}
i18n_mc <- function(z,lang) {
  if(lang != "vi") return(mc_insight(z))
  s <- z$summary
  paste0("Ảnh chụp Monte Carlo (",z$settings$B," lần lặp yêu cầu): ",
    paste(sprintf("%s: độ chệch thực nghiệm %+.3f, độ bao phủ %.1f%%, hợp lệ %d, thất bại %d",
      method_names(s$method,lang),s$bias,100*s$coverage,s$valid,s$failed),collapse="; "),
    ". Độ chệch thực nghiệm là trung bình sai số qua các lần lặp hợp lệ. Độ bao phủ và độ chệch có bất định Monte Carlo.")
}

dt_options <- function(lang, page_length=NULL) {
  opts <- list(scrollX=TRUE)
  if(!is.null(page_length)) opts$pageLength <- page_length
  if(lang=="vi") opts$language <- list(
    search="Tìm kiếm:", lengthMenu="Hiển thị _MENU_ dòng",
    info="Hiển thị _START_–_END_ trong tổng số _TOTAL_ dòng",
    infoEmpty="Không có dữ liệu", infoFiltered="(lọc từ _MAX_ dòng)",
    zeroRecords="Không tìm thấy kết quả", emptyTable="Không có dữ liệu",
    paginate=list(first="Đầu",last="Cuối",`next`="Tiếp",previous="Trước"))
  opts
}
