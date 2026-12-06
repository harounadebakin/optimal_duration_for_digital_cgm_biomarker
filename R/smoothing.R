# Released-time representation only; no reliability estimation.
basis_spec <- function(kind,k) {
  b <- if(kind=='spline') fda::create.bspline.basis(c(0,24),nbasis=k,norder=4) else fda::create.fourier.basis(c(0,24),nbasis=k,period=24)
  X <- fda::eval.basis(seq(0,23.75,.25),b)
  P <- fda::eval.penalty(b,2)
  P <- (P+t(P))/2
  list(X=X,P=P*sum(X^2)/sum(diag(P)))
}
fit_curve <- function(y,s,lambda,train=which(is.finite(y))) {
  X <- s$X[train,,drop=FALSE]
  A <- crossprod(X)+lambda*s$P
  coef <- solve(A,crossprod(X,y[train]))
  as.vector(s$X%*%coef)
}
run_smoothing <- function(input,out) {
  dir.create(out,recursive=TRUE,showWarnings=FALSE)
  g <- read.csv(file.path(input,'trajectories.csv')); c <- read.csv(file.path(input,'cohort.csv'))
  groups <- split(g,interaction(g$subject,g$device,g$date,drop=TRUE))
  groups <- lapply(groups,function(z) {z<-z[order(z$minute),];stopifnot(identical(as.integer(z$minute),seq(0L,1425L,15L)),sum(is.finite(z$glucose))>=87,all(is.finite(z$glucose[c(1,96)])));z})
  folds <- split(2:95,cut(2:95,8,labels=FALSE))
  scores <- list(); fitted <- list(); diagnostics <- list(); selected <- list(); coordinates <- list()
  for(device in unique(g$device)) {
    ids <- c$subject[c$device==device & c$included]
    zz <- Filter(function(z) z$device[1]==device && z$subject[1]%in%ids,groups)
    Y <- do.call(cbind,lapply(zz,function(z)z$glucose)); subjects <- vapply(zz,function(z)z$subject[1],character(1))
    for(kind in c('spline','fourier')) {
      candidates <- expand.grid(k=if(kind=='spline') c(12,24,36,48,60,72) else c(13,25,37,49,61,73),lambda=c(.0001,.001,.01,.03,.1,.3,1,3,10,30,100))
      for(j in seq_len(nrow(candidates))) {
        s <- basis_spec(kind,candidates$k[j]); lam <- candidates$lambda[j]
        # Cache linear prediction operators by observed mask and fold.
        cache <- new.env(parent=emptyenv()); loss <- numeric(ncol(Y)); peak <- trough <- rmse <- numeric(ncol(Y)); outside <- numeric(ncol(Y)); min_rc <- 1
        for(i in seq_len(ncol(Y))) {
          y <- Y[,i]; ss <- 0; nn <- 0
          for(f in folds) {
            tr <- setdiff(which(is.finite(y)),f); te <- intersect(which(is.finite(y)),f)
            key <- paste(tr,collapse=',')
            if(!exists(key,cache,inherits=FALSE)) { X <- s$X[tr,,drop=FALSE]; A <- crossprod(X)+lam*s$P; rc <- rcond(A); stopifnot(is.finite(rc),rc>1e-12); min_rc <- min(min_rc,rc); assign(key,s$X%*%solve(A,t(X)),cache) }
            pred <- get(key,cache,inherits=FALSE)%*%y[tr]; ss <- ss+sum((pred[te]-y[te])^2); nn <- nn+length(te)
          }
          loss[i] <- ss/nn
          o <- which(is.finite(y)); key <- paste(o,collapse=',')
          if(!exists(key,cache,inherits=FALSE)) {
            X <- s$X[o,,drop=FALSE]; A <- crossprod(X)+lam*s$P
            rc <- rcond(A); stopifnot(is.finite(rc),rc>1e-12); min_rc <- min(min_rc,rc)
            assign(key,s$X%*%solve(A,t(X)),cache)
          }
          p <- as.vector(get(key,cache,inherits=FALSE)%*%y[o]); stopifnot(all(is.finite(p)))
          peak[i] <- max(p[o])-max(y[o]); trough[i] <- min(p[o])-min(y[o])
          rmse[i] <- sqrt(mean((p[o]-y[o])^2)); outside[i] <- sum(p<40|p>400)
        }
        candidates$cv_rmse[j] <- sqrt(mean(tapply(loss,subjects,mean)))
        candidates$mean_peak_error[j] <- mean(tapply(peak,subjects,mean))
        candidates$mean_abs_peak_error[j] <- mean(tapply(abs(peak),subjects,mean))
        candidates$mean_trough_error[j] <- mean(tapply(trough,subjects,mean))
        candidates$mean_fit_rmse[j] <- mean(tapply(rmse,subjects,mean))
        candidates$outside_range[j] <- sum(outside)
        candidates$min_rcond[j] <- min_rc
      }
      candidates$device <- device; candidates$basis <- kind; scores[[length(scores)+1L]] <- candidates
      best <- candidates[order(candidates$cv_rmse,candidates$k,-candidates$lambda),][1,]; selected[[length(selected)+1L]] <- best
      s <- basis_spec(kind,best$k); Q <- qr.Q(qr(s$X/sqrt(96))); Q <- sweep(Q,2,ifelse(diag(qr.R(qr(s$X/sqrt(96))))<0,-1,1),'*')
      for(z in zz) {
        y <- z$glucose; p <- fit_curve(y,s,best$lambda); o <- which(is.finite(y)); stopifnot(all(is.finite(p)))
        z$basis <- kind; z$fitted <- p; fitted[[length(fitted)+1L]] <- z
        diagnostics[[length(diagnostics)+1L]] <- data.frame(subject=z$subject[1],device=device,date=z$date[1],basis=kind,rmse=sqrt(mean((p[o]-y[o])^2)),mae=mean(abs(p[o]-y[o])),peak_error=max(p[o])-max(y[o]),trough_error=min(p[o])-min(y[o]),endpoint_error=max(abs(p[c(1,96)]-y[c(1,96)])),outside_range=sum(p<40|p>400))
        coordinates[[length(coordinates)+1L]] <- data.frame(subject=z$subject[1],device=device,date=z$date[1],basis=kind,coordinate=seq_len(ncol(Q)),value=as.vector(crossprod(Q,p/sqrt(96))))
      }
      write.csv(data.frame(minute=seq(0,1425,15),Q),file.path(out,paste0('basis_',sub(' GL','',device),'_',kind,'.csv')),row.names=FALSE)
    }
  }
  for(n in c('scores','selected','fitted','diagnostics','coordinates')) write.csv(do.call(rbind,get(n)),file.path(out,paste0(n,'.csv')),row.names=FALSE,na='')
  writeLines(capture.output(sessionInfo()),file.path(out,'session_info.txt'))
}
