# Profile marginal REML: total variance analytically profiled; fraction optimized.
fit_coordinate <- function(y, groups, rho) {
 n <- length(y); stopifnot(n>1,all(is.finite(y)))
 if (max(abs(y-mean(y)))<1e-10) return(c(b=0,w=0,mean=mean(y),objective=0,fraction=0))
 calc <- function(f, full=FALSE) {
  a <- z <- q <- ld <- 0
  for(g in groups){ R <- rho^g$lag; diag(R)<-1; H <- f+(1-f)*R
   U <- chol(H); v <- forwardsolve(t(U),y[g$idx]); u <- forwardsolve(t(U),rep(1,length(g$idx)))
   a<-a+sum(u*u); z<-z+sum(u*v); q<-q+sum(v*v); ld<-ld+2*sum(log(diag(U))) }
  s <- max((q-z*z/a)/(n-1), .Machine$double.xmin); obj <- ld+log(a)+(n-1)*log(s)
  if(full) c(b=f*s,w=(1-f)*s,mean=z/a,objective=obj,fraction=f) else obj
 }
 o<-optimize(calc,c(0,1-1e-7),tol=1e-7); f<-c(0,o$minimum,1-1e-7); calc(f[which.min(vapply(f,calc,0.0))],TRUE)
}
make_groups <- function(subject,date) lapply(split(seq_along(subject),subject),function(i) list(idx=i,lag=abs(outer(as.numeric(as.Date(date[i])),as.numeric(as.Date(date[i])), '-'))))
fit_all <- function(Y,g,rho,cores=1L) {
 a<-parallel::mclapply(seq_len(ncol(Y)),function(k) fit_coordinate(Y[,k],g,rho),mc.cores=cores,mc.preschedule=TRUE)
 stopifnot(all(vapply(a,is.numeric,TRUE))); do.call(rbind,a)
}
