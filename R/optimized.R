# Exact rank-one profile of the original marginal REML objective.
prepare_stats <- function(Y,g,rho) {
 Y<-as.matrix(Y); stopifnot(abs(rho)<1,all(is.finite(Y)))
 a<-ld<-numeric(length(g)); u<-v<-matrix(0,length(g),ncol(Y))
 for(i in seq_along(g)) {
  z<-g[[i]]; R<-rho^z$lag; diag(R)<-1; L<-t(chol(R))
  one<-forwardsolve(L,rep(1,length(z$idx))); yy<-forwardsolve(L,Y[z$idx,,drop=FALSE]); a[i]<-sum(one^2); u[i,]<-crossprod(one,yy)/a[i]; v[i,]<-colSums((yy-one%o%u[i,])^2); ld[i]<-2*sum(log(diag(L)))
 }
 list(a=a,u=u,v=v,ld=ld,n=vapply(g,function(z) length(z$idx),1L),Y=Y,g=g)
}
fast_coordinate <- function(s,k,m=rep(1,length(s$a))) {
 stopifnot(length(m)==length(s$a),all(m>=0),all(m==floor(m)))
 n<-sum(m*s$n); stopifnot(n>1)
 y<-s$Y[unlist(lapply(seq_along(m),function(i) if(m[i]>0) s$g[[i]]$idx else integer())),k]
 if(max(abs(y-mean(y)))<1e-10) return(c(b=0,w=0,mean=sum(m*s$n*s$u[,k])/n,objective=0,fraction=0))
 calc<-function(f,full=FALSE) {
  h<-1-f; den<-h+f*s$a; weights<-m*s$a/den; A<-sum(weights); mu<-sum(weights*s$u[,k])/A
  q<-sum(m*s$v[,k])/h+sum(weights*(s$u[,k]-mu)^2)
  scale<-max(q/(n-1),.Machine$double.xmin)
  obj<-sum(m*(s$ld+(s$n-1)*log(h)+log(den)))+log(A)+(n-1)*log(scale)
  if(full) c(b=f*scale,w=h*scale,mean=mu,objective=obj,fraction=f) else obj
 }
 o<-optimize(calc,c(0,1-1e-7),tol=1e-7); f<-c(0,o$minimum,1-1e-7); calc(f[which.min(vapply(f,calc,0.0))],TRUE)
}
fast_all<-function(Y,g,rho,cores=1L,m=rep(1,length(g))) {
 s<-prepare_stats(Y,g,rho); do.call(rbind,parallel::mclapply(seq_len(ncol(Y)),function(k) fast_coordinate(s,k,m),mc.cores=cores))
}
