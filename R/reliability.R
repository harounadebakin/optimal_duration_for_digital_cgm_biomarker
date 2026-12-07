variance_factor <- function(D,rho) {
 stopifnot(length(D)==1,D>=1,D==as.integer(D),abs(rho)<1)
 h<-seq_len(D-1); (D+2*sum((D-h)*rho^h))/D^2
}
reliability <- function(b,w,a) { stopifnot(all(b>=0),all(w>=0),a>0); ifelse(b+a*w>0,b/(b+a*w),NA_real_) }
