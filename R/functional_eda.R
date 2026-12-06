functional_eda <- function(x, centered=FALSE) {
  x <- x[order(x$subject,x$date,x$minute),]
  g <- split(seq_len(nrow(x)), interaction(x$subject,x$date,drop=TRUE))
  stopifnot(all(lengths(g)==96),all(vapply(g,function(j) identical(as.integer(x$minute[j]),seq(0L,1425L,15L)),logical(1))))
  Y <- t(vapply(g,function(j) x$fitted[j],numeric(96)))
  stopifnot(all(is.finite(Y)))
  id <- vapply(g,function(j) x$subject[j[1]],character(1)); dates <- as.Date(vapply(g,function(j) x$date[j[1]],character(1)))
  if(centered) Y <- Y-rowMeans(Y)
  groups <- split(seq_len(nrow(Y)),id); stopifnot(all(lengths(groups)>1))
  M <- t(vapply(groups,function(j) colMeans(Y[j,,drop=FALSE]),numeric(96)))
  mu <- colMeans(M); B <- cov(M)
  W <- Reduce(`+`,lapply(groups,function(j) cov(Y[j,,drop=FALSE])))/length(groups)
  E <- Y-M[match(id,rownames(M)),,drop=FALSE]
  lag <- do.call(rbind,lapply(1:8,function(h){
    z <- lapply(groups,function(j){ a <- match(dates[j]+h,dates[j]); ok <- !is.na(a); if(!any(ok)) return(NULL); c(pairs=sum(ok),cross=mean(rowMeans(E[j[ok],,drop=FALSE]*E[j[a[ok]],,drop=FALSE]))) })
    z <- Filter(Negate(is.null),z); if(!length(z)) return(data.frame(lag=h,participants=0,pairs=0,cross=NA_real_)); z <- do.call(rbind,z); data.frame(lag=h,participants=nrow(z),pairs=sum(z[,1]),cross=mean(z[,2]))
  }))
  eig <- function(C,level){ e <- eigen(C/96,symmetric=TRUE); list(values=data.frame(level=level,component=1:96,eigenvalue=e$values),functions=data.frame(level=level,component=rep(1:4,each=96),minute=rep(seq(0,1425,15),4),value=as.vector(e$vectors[,1:4]*sqrt(96)))) }
  b <- eig(B,'participant means'); w <- eig(W,'within participant')
  surface <- function(C,level) { d <- sqrt(pmax(diag(C),0)); r <- C/outer(d,d); r[!is.finite(r)] <- NA_real_; data.frame(level=level,t1=rep(seq(0,1425,15),96),t2=rep(seq(0,1425,15),each=96),covariance=as.vector(C),correlation=as.vector(r)) }
  list(profile=data.frame(minute=seq(0,1425,15),mean=mu,between_sd=sqrt(diag(B)),within_sd=sqrt(diag(W))),means=data.frame(subject=rep(rownames(M),each=96),minute=rep(seq(0,1425,15),nrow(M)),value=as.vector(t(M))),surface=rbind(surface(B,'participant means'),surface(W,'within participant')),lag=lag,eigenvalues=rbind(b$values,w$values),eigenfunctions=rbind(b$functions,w$functions),distance=data.frame(subject=id,date=dates,distance=sqrt(rowMeans(E^2))),summary=data.frame(participants=nrow(M),days=nrow(Y),mean_glucose=mean(mu),between_mean_variance=mean(diag(B)),within_variance=mean(diag(W))))
}
