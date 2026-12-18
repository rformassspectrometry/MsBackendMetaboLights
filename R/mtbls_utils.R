################################################################################
## Utility functions for MetaboLights
##
################################################################################

#' @title Utility functions for the MetaboLights repository
#'
#' @name MetaboLights-utils
#'
#' @description
#'
#' [MetaboLights](https://www.ebi.ac.uk/metabolights/) is one of the main
#' public repositories for deposition of metabolomics experiments including
#' (raw) mass spectrometry (MS) and NMR data files and experimental/analysis
#' results. The experimental metadata and results are stored as plain text
#' files in ISA-tab format. Each MetaboLights experiment must provide a
#' file describing the samples analyzed and at least one *assay* file that
#' links between the experimental samples and the (raw and processed) data
#' files with quantification of metabolites/features in these samples.
#'
#' Each experiment in MetaboLights is identified with its unique identifier,
#' starting with *MTBLS* followed by a number. The data (metadata files and
#' MS/NMR data files) of an experiment are available through the repository's
#' ftp server.
#'
#' The functions listed here allow to query and retrieve information of a
#' data set/experiment from MetaboLights.
#'
#' - `mtbls_ftp_path()`: returns the FTP path for a provided MetaboLights ID.
#'   With `mustWork = TRUE` (the default) the function throws an error if
#'   the path is not accessible (either because the data set does not exist or
#'   no internet connection is available). The function returns a
#'   `character(1)` with the FTP path to the data set folder.
#'
#' - `mtbls_list_files()`: returns the available files (and directories) for the
#'   specified MetaboLights data set (i.e., the FTP directory content of the
#'   data set). The function returns a `character` vector with the relative
#'   file names to the absolute FTP path (`mtbls_ftp_path()`) of the data set.
#'   Parameter `pattern` allows to filter the file names and define which
#'   file names should be returned.
#'
#' - `mtbls_assay_data()`: retrieves one of the *assay* files for a
#'   MetaboLights data set (parameter `mtblsId`) returning its content as a
#'   `data.frame`. Parameter `assayName` allows to specify which assay file to
#'   load (if multiple are available).
#'
#' - `mtbls_sample_data()`: gets the *sample* file for a MetaboLights data set
#'   (parameter `mtblsId`) and returns its content as a `data.frame`.
#'
#' - `mtbls_metadata()`: gets one *assay* file for the specified MetaboLights
#'   data set (parameter `mtblsId`) and merges it with the respective *sample*
#'   information returning the content as a `data.frame`. Optional parameters
#'   `keepOntology`, `keepProtocol` and `simplify` allow to restrict the
#'   returned content to fewer columns.
#'
#' - `mtbls_cached_data_files()`: lists locally cached data files from
#'   MetaboLights. Since this function evaluates only local content it does not
#'   require an internet connection. With the default parameters all available
#'   data files are listed. The parameters can be used to restrict the lookup.
#'
#' - `mtbls_sync_data_files()`: synchronize data files of a specifies
#'   MetaboLights data set eventually downloading and locally caching them.
#'   Parameter `fileName` allows to specify names of selected data files to
#'   sync.
#'
#' - `mtbls_delete_cache()`: removes all local content for the MetaboLights
#'   data set with ID `mtblsId`. This will delete eventually present
#'   locally cached data files for the specified data set. This does not
#'   change any other data eventually present in the local `BiocFileCache`.
#'
#' @details
#'
#' File names are returned in **alphabetic order**.
#'
#' @param x `character(1)` with the ID of the MetaboLights data set (usually
#'     starting with a *MTBLS* followed by a number).
#'
#' @param mtblsId `character(1)` with the ID of a **single** MetaboLights data
#'     set/experiment.
#'
#' @param assayName `character` with the file names of assay files of the data
#'     set. If not provided (`assayName = character()`, the default), MS data
#'     files of all data set's assays are loaded. Use
#'     `mtbls_list_files(<MetaboLights ID>, pattern = "^a_")` to list all
#'     available assay files of a data set `<MetaboLights ID>`.
#'
#' @param mustWork for `mtbls_ftp_path()`: `logical(1)` whether the validity of
#'     the path should be verified or not. By default (with `mustWork = TRUE`)
#'     the function throws an error if either the data set does not exist or
#'     if the folder can not be accessed (e.g. if no internet connection is
#'     available).
#'
#' @param pattern for `mtbls_list_files()`, `mtbls_sync_data_files()` and
#'     `mtbls_cached_data_files()`: `character(1)` defining a pattern
#'     to filter the file names, such as `pattern = "^a_"` to retrieve the
#'     file names of all assay files of the data set (i.e., files with a name
#'     starting with `"a_"`). This parameter is passed to the [grepl()]
#'     function.
#'
#' @param fileName for `mtbls_sync_data_files()` and
#'     `mtbls_cached_data_files()`: optional `character`
#'     defining the names of specific data files of a data set that should be
#'     downloaded and cached.
#'
#' @param keepOntology for `mtbls_metadata()`: `logical(1)` whether to keep
#'     columns related to ontology. Default is `TRUE`.
#'
#' @param keepProtocol for `mtbls_metadata()`: `logical(1)` whether to keep
#'     columns with information related to protocols. Default is `TRUE`.
#'
#' @param simplify for `mtbls_metadata()`: `logical(1)` whether to simplify
#'     the result removing columns with only missing data or duplicated content.
#'     Default is `FALSE`.
#'
#' @return
#'
#' - For `mtbls_ftp_path()`: `character(1)` with the ftp path to the specified
#'   data set on the MetaboLights ftp server.
#' - For `mtbls_list_files()`: `character` with the names of the files in the
#'   data set's base ftp directory.
#' - For `mtbls_sync_data_files()` and `mtbls_cached_data_files()`: a
#'   `data.frame` with the MetaboLights ID, the assay name(s) and remote and
#'   local file names of the synchronized data files.
#'
#' @author Johannes Rainer, Philippine Louail
#'
#' @examples
#'
#' ## INFO: adding a small pause to ensure unit test don't fail on the
#' ## Bioconductor build systems
#' Sys.sleep(5)
#'
#' ## Get the FTP path to the data set MTBLS2
#' mtbls_ftp_path("MTBLS2")
#'
#' ## Retrieve available files (and directories) for the data set MTBLS2
#' mtbls_list_files("MTBLS2")
#'
#' ## Retrieve the available assay files (file names starting with "a_").
#' afiles <- mtbls_list_files("MTBLS2", pattern = "^a_")
#' afiles
#'
#' ## Read the content of one file. Connections to the MetaboLights ftp server
#' ## are limited and might fail, thus we use the `retry()` function to
#' ## retry on failure for 5 times (waiting `i * sleep_mult` seconds in between)
#' a <- MsCoreUtils::retry(
#'     read.table(paste0(mtbls_ftp_path("MTBLS2"), afiles[1L]),
#'     header = TRUE, sep = "\t", check.names = FALSE),
#'     ntimes = 5, sleep_mult = 4)
#' head(a)
#'
#' ## INFO: adding a small pause to ensure unit test don't fail on the
#' ## Bioconductor build systems
#' Sys.sleep(5)
#'
#' ## Get the assay information for one MTBLS data set
#' mtbls_assay_data("MTBLS2")
#'
#' ## Get the sample information for one data set
#' mtbls_sample_data("MTBLS2")
#'
NULL

#' @rdname MetaboLights-utils
#'
#' @export
mtbls_ftp_path <- function(x = character(), mustWork = TRUE) {
    if (length(x) != 1L)
        stop("'x' has to be a single ID.")
    res <- paste0("ftp://ftp.ebi.ac.uk/pub/databases/metabolights/",
                  "studies/public/", x, "/")
    if (mustWork)
        mtbls_list_files(x)
    res
}

#' @importFrom curl new_handle handle_setopt curl
#'
#' @importFrom MsCoreUtils retry
#'
#' @rdname MetaboLights-utils
#'
#' @export
mtbls_list_files <- function(x = character(), pattern = NULL) {
    cu <- new_handle()
    handle_setopt(cu, ftp_use_epsv = TRUE, dirlistonly = TRUE)
    tryCatch({
        con <- retry(
            curl(url = mtbls_ftp_path(x, mustWork = FALSE), "r", handle = cu),
            sleep_mult = .sleep_mult(), verbose = TRUE,
            retry_on = .RETRY_PATTERN)
    }, error = function(e) {
        stop("Failed to connect to MetaboLights. No internet connection? ",
             "Does the data set \"", x, "\" exist?\n - ", e$message,
             call. = FALSE)
    })
    fls <- retry(readLines(con), sleep_mult = .sleep_mult(),
                 retry_on = .RETRY_PATTERN, verbose = TRUE)
    close(con)
    if (length(pattern))
        fls[grepl(pattern, fls)]
    else fls
}

#' retrieves and reads the/all assay data file(s) for a given MetaboLights
#' data set and returns it/them as a `list` of `data.frame`s. The file
#' names of the respective assay data file(s) are reported as `names()` of
#' the returned `list`.
#'
#' @param x `character(1)` with the MetaboLights ID of the data set.
#'
#' @importFrom utils read.table
#'
#' @noRd
.mtbls_assay_list <- function(x = character()) {
    fpath <- mtbls_ftp_path(x, mustWork = FALSE)
    a_fls <- mtbls_list_files(x, pattern = "^a_")
    res <- lapply(a_fls, function(z) {
        retry(read.table(paste0(fpath, z),
                         sep = "\t", header = TRUE,
                         check.names = FALSE),
              sleep_mult = .sleep_mult(),
              retry_on = .RETRY_PATTERN, verbose = TRUE)
    })
    names(res) <- a_fls
    res
}

#' Extract the MS data files from MTBLS assay tables'
#' *Derived Spectral Data File* column(s). The function checks all present
#' columns in the provided `data.frame` and returns the content of the first of
#' these columns with files matching the provided `pattern`.
#'
#' @param x `data.frame` representing the content of an *assay* ISA file from
#'     MetaboLights.
#'
#' @param pattern `character(1)` with supported data types.
#'
#' @return `character` with the file names matching the provided pattern.
#'
#' @noRd
.mtbls_data_file_from_assay <-
    function(x, pattern = "mzML$|CDF$|cdf$|mzXML$",
             colname = "Derived Spectral Data File") {
        cls <- which(colnames(x) == colname)
        res <- character()
        for (i in cls) {
            keep <- grepl(pattern, x[[i]])
            if (any(keep)) {
                res <- x[[i]][keep]
                break
            }
        }
        res
    }

################################################################################
##
## File caching utils
##
################################################################################

#' @rdname MetaboLights-utils
#'
#' @export
mtbls_sync_data_files <- function(mtblsId = character(),
                                  assayName = character(),
                                  pattern = "mzML$|CDF$|cdf$|mzXML$",
                                  fileName = character()) {
    if (!length(mtblsId))
        stop("No MetaboLights data set ID provided with parameter 'mtblsId'")
    if (length(mtblsId) > 1)
        stop("Only a single MetaboLights ID can be submitted at a time")
    .mtbls_data_files(mtblsId, assayName, pattern, fileName)
}

#' @rdname MetaboLights-utils
#'
#' @export
mtbls_cached_data_files <- function(mtblsId = character(),
                                    assayName = character(),
                                    pattern = "*", fileName = character()) {
    res <- .mtbls_data_files_offline(mtblsId = mtblsId, assayName = assayName,
                                     pattern = pattern)
    if (length(fileName)) {
        keep <- basename(res$derived_spectral_data_file) %in% fileName
        if (!any(keep))
            stop("None of the 'fileName' found in data set \"", mtblsId, "\"")
        res <- res[keep, ]
    }
    res
}

.mtbls_fix_file_names <- function(mtblsId = character(),
                                  fileName = character()) {
    paste0(mtblsId, "_", fileName)
}

#' Get information on data files for a given MTBLS ID/assay eventually
#' downloading and caching them. This function needs an active internet
#' connection as it queries the MTBLS ftp server for available data files
#' that are then cached. The function returns the **local** file names
#' **from the cache**.
#'
#' The function:
#' - retrieves all "Derived Data Files" for all assays (or for specified assays)
#'   for one MetaboLights ID.
#' - uses BiocFileCache to cache these files, i.e. downloading them if they
#'   are not yet cached.
#' - returns a `data.frame` with all information.
#'
#' This `data.frame` has one row per data file with columns:
#' - `"rid"`: the BiocFileCache ID of each file.
#' - `"mtbls_id"`: the MTBLS ID
#' - `"mtbls_assay_name"`: the name of the assay file for each data file
#' - `"mtbls_assay_id"`: the ID of the assay file for each data file, i.e. the
#'   index of the assay in the (alphabetically sorted) list of all assays of
#'   the data set. It does not depend on `assayName`.
#' - `"derived_spectral_data_file"`: the name of the data file in the assay
#'   file/table
#' - `"rpath"`: the name of the cached data file (full local path)
#'
#' @note
#'
#' Download from MsBackendMetaboLights is tried 3 times with an increasing time
#' delay between tries that can be configured using the
#' `"metabolights.sleep_mult"` option.
#'
#' @importFrom BiocFileCache BiocFileCache
#'
#' @importMethodsFrom BiocFileCache bfcrpath bfcmeta<-
#'
#' @importFrom utils capture.output URLencode
#'
#' @noRd
.mtbls_data_files <- function(mtblsId = character(), assayName = character(),
                              pattern = "mzML$|CDF$|mzXML$",
                              fileName = character()) {
    assays <- .mtbls_assay_list(mtblsId)
    assays <- assays[sort(names(assays))]
    anames <- names(assays)
    if (length(assayName)) {
        if (!all(assayName %in% anames))
            stop("Not all assay names defined with 'assayName' are available ",
                 "for ", mtblsId, ". Available assay names are: \n",
                 paste0(" - \"", anames, "\"", collapse = "\n"), call. = FALSE)
        assays <- assays[anames %in% assayName]
    }
    fpath <- mtbls_ftp_path(mtblsId, mustWork = FALSE)
    dfiles <- lapply(assays, .mtbls_data_file_from_assay, pattern = pattern)
    ffiles <- unlist(dfiles, use.names = FALSE)
    if (!length(ffiles)) {
        ## Failsafe; use evaluate also raw data file
        dfiles <- lapply(assays, .mtbls_data_file_from_assay, pattern = pattern,
                         colname = "Raw Spectral Data File")
        ffiles <- unlist(dfiles, use.names = FALSE)
        if (!length(ffiles))
            stop("No files matching the provided file pattern found for ",
                 "MetaboLights data set ", mtblsId, ".", call. = FALSE)
        else
            message("Used data files from the assay's column \"Raw Spectral ",
                    "Data File\" since none were available in column ",
                    "\"Derived Spectral Data File\".")
    }
    if (length(fileName)) {
        keep <- basename(ffiles) %in% fileName
        if (!any(keep))
            stop("None of the 'fileName' found in data set \"", mtblsId, "\"")
        ffiles <- ffiles[keep]
        dfiles <- lapply(dfiles, function(z) z[basename(z) %in% fileName])
    }
    ## Cache files
    bfc <- BiocFileCache()
    assay_idx <- match(rep(names(dfiles), lengths(dfiles)), anames)
    lfiles <- .bfc_cache_files(URLencode(paste0(fpath, ffiles)), bfc,
                                paste0(mtblsId, "_", assay_idx))
    ## Remove 0 size files and re-run
    fsize <- file.size(lfiles)
    fsize[is.na(fsize)] <- 0
    unlink(lfiles[fsize == 0])
    if (any(fsize == 0)) {
        message("Resuming failed downloads")
        ## Remove from file cache
        b <- as.data.frame(bfcinfo(bfc))
        rid <- b$rid[b$rpath %in% lfiles[fsize == 0]]
        if (length(rid)) bfcremove(bfc, rids = rid)
        mis <- .bfc_cache_files(URLencode(paste0(fpath, ffiles[fsize == 0])),
                                bfc,
                                paste0(mtblsId, "_", assay_idx[fsize == 0]))
        names(lfiles)[match(mis, lfiles)] <- names(mis)
    }
    ## Add and store metadata to the cached files
    mdata <- data.frame(
        rid = names(lfiles),
        mtbls_id = mtblsId,
        mtbls_assay_name = rep(names(dfiles), lengths(dfiles)),
        mtbls_assay_id = assay_idx,
        derived_spectral_data_file = unlist(dfiles, use.names = FALSE))
    .mtbls_update_mtbls_table(bfc, mdata)
    mdata$rpath <- lfiles
    mdata[order(mdata$rpath), , drop = FALSE]
}

#' Add the metadata `x` of cached data files to the *MTBLS* table of the
#' BiocFileCache, keeping the metadata of all other (still) cached files.
#' For backward compatibility, columns missing in a table created by a
#' previous package version (e.g. `"mtbls_assay_id"`) are filled with `NA`.
#'
#' @importMethodsFrom BiocFileCache bfcmeta bfcrid
#'
#' @importFrom MsCoreUtils rbindFill
#'
#' @noRd
.mtbls_update_mtbls_table <- function(bfc, x) {
    if (.mtbls_has_mtbls_table(bfc)) {
        m <- bfcmeta(bfc, "MTBLS")
        keep <- !(m$rid %in% x$rid) & (m$rid %in% bfcrid(bfc))
        if (any(keep))
            x <- rbindFill(m[keep, ], x)
    }
    bfcmeta(bfc, name = "MTBLS", overwrite = TRUE) <- x
}

.bfc_cache_files2 <- function(x, bfc, mtblsAssayId = "MTBLS_1") {
    ## bfcadd(bfc, rname = "MTBLS39_1_CS063A.cdf", fpath = <url>)
    ## bfcrpath() ... arguments to pass to `bfcadd()`. fname = "exact"
    ## maybe use `bfcpath()` to just display the path of the resource without
    ## bfcadd() and, if not there, manyally call bfcadd? aaah, does only take
    ## rids, not rname.
}

#' Helper's helper to just run the caching operation on a provided set of
#' files.
#'
#' @importFrom BiocFileCache bfcupdate
#'
#' @noRd
.bfc_cache_files <- function(x, bfc, mtblsAssayId = "MTBLS_1") {
    if (length(mtblsAssayId) != length(x))
        mtblsAssayId <- rep(mtblsAssayId[1L], length(x))
    unlist(lapply(seq_along(x), function(i) {
        cached_file_name <- paste0(mtblsAssayId[i], "_", basename(x[i]))
        ## Avoid requesting the ftp server if the file is already cached
        res <- bfcquery(bfc, cached_file_name, field = "rpath")
        if (nrow(res) == 1L && file.exists(res$rpath)) {
            f <- res$rpath
            names(f) <- res$rid
        } else {
            f <- retry(bfcrpath(bfc, x[i], fname = "exact"),
                       sleep_mult = .sleep_mult(), verbose = TRUE,
                       retry_on = .RETRY_PATTERN, warningsAsErrors = TRUE)
            if (!length(f))
                stop("Failed to cache file \"", x[i], "\".", call. = FALSE)
            if (basename(f) == basename(x[i])) {
                ## Rename file name to <MTBLS>_<ASSAY_ID>_<FILENAME> to avoid
                ## overwriting files from other data sets with same file name
                fnew <- normalizePath(file.path(dirname(f), cached_file_name),
                                      mustWork = FALSE)
                rids <- names(f)
                if (!file.exists(fnew)) {
                    f <- normalizePath(f)
                    if (!file.exists(f))
                        stop("File \"", f, "\" does not exist. Failed to ",
                             "download data from MetaboLights.", call. = FALSE)
                    if (!file.rename(f, fnew))
                        stop("Failed to rename cached file \"", f, "\" to \"",
                             fnew, "\".", call. = FALSE)
                    suppressWarnings(bfcupdate(bfc, rids = rids, rpath = fnew,
                                               ask = FALSE, progress = FALSE))
                }
                names(fnew) <- rids
                f <- fnew
            }
        }
        f
    }))
}

#' Check for a given MTBLS ID and assay IDs/file names if we have cached data
#' files. This function is supposed to work also offline using only previously
#' cached content. In contrast to `.mtbls_data_files()`, this function just
#' queries the BiocFileCache for content and returns a `data.frame` with
#' all cached data files for a given MTBLS ID, assay name and pattern. The
#' returned `data.frame` has the same format as the one returned by
#' `.mtbls_data_files()`.
#'
#' @importMethodsFrom BiocFileCache bfcquery
#'
#' @noRd
.mtbls_data_files_offline <- function(mtblsId = character(),
                                      assayName = character(),
                                      pattern = "mzML$|CDF$|mzXML$") {
    bfc <- BiocFileCache()
    if (!.mtbls_has_mtbls_table(bfc))
        stop("No local MetaboLights cache available. Please re-run with ",
             "'offline = FALSE' first.", call. = FALSE)
    res <- as.data.frame(bfcquery(bfc, mtblsId, field = "mtbls_id"))
    if (length(assayName)) {
        res <- res[res$mtbls_assay_name %in% assayName, ]
    }
    res <- res[grepl(pattern, res$derived_spectral_data_file), ]
    if (!nrow(res))
        stop("No locally cached data files found for the specified ",
             "parameters.", call. = FALSE)
    res <- res[, c("rid", "mtbls_id", "mtbls_assay_name", "mtbls_assay_id",
                   "derived_spectral_data_file", "rpath")]
    res[order(res$rpath), , drop = FALSE]
}

#' @importMethodsFrom BiocFileCache bfcmetalist
#'
#' @noRd
.mtbls_has_mtbls_table <- function(bfc) {
    any(bfcmetalist(bfc) == "MTBLS")
}

#' @rdname MetaboLights-utils
#'
#' @importFrom BiocFileCache bfcremove bfcinfo
#'
#' @export
mtbls_delete_cache <- function(mtblsId = character()) {
    bfc <- BiocFileCache()
    b <- as.data.frame(bfcinfo(bfc))
    if (nrow(b) && any(colnames(b) == "mtbls_id")) {
        if (length(mtblsId)) {
            rem <- b[b$mtbls_id %in% mtblsId, ]
            bfcremove(bfc, rids = rem$rid)
        }
    }
}

#' @rdname MetaboLights-utils
#'
#' @importFrom utils menu
#'
#' @export
mtbls_assay_data <- function(mtblsId = character(), assayName = character()) {
    if (!length(mtblsId))
        return(data.frame())
    all_fls <- mtbls_list_files(mtblsId)
    assays <- grep("^a", all_fls, value = TRUE)
    if (length(assayName)) {
        if (any(assayName %in% assays))
            assays <- assayName
        else stop("Specified assay \"", assayName, "\" does not exist.",
                  call. = FALSE)
    }
    if (length(assays) > 1) {
        message("Multiple assay files found:\n")
        sel <- menu(assays, title = "Please choose assay file:")
        assays <- assays[sel]
    }
    fpath <- mtbls_ftp_path(mtblsId, mustWork = FALSE)
    retry(read.table(paste0(fpath, assays), header = TRUE, sep = "\t",
                     check.names = FALSE, comment.char = "", quote = ""),
          sleep_mult = .sleep_mult(), retry_on = .RETRY_PATTERN,
          verbose = TRUE)
}

#' @rdname MetaboLights-utils
#'
#' @export
mtbls_sample_data <- function(mtblsId = character()) {
    if (!length(mtblsId))
        return(data.frame())
    all_fls <- mtbls_list_files(mtblsId)
    x <- grep("^s", all_fls, value = TRUE)
    fpath <- mtbls_ftp_path(mtblsId, mustWork = FALSE)
    retry(read.table(paste0(fpath, x), header = TRUE, sep = "\t",
                     check.names = FALSE, comment.char = "", quote = ""),
          sleep_mult = .sleep_mult(), retry_on = .RETRY_PATTERN,
          verbose = TRUE)
}

#' @rdname MetaboLights-utils
#'
#' @export
mtbls_metadata <- function(mtblsId = character(), assayName = character(),
                           keepOntology = TRUE, keepProtocol = TRUE,
                           simplify = FALSE) {
    if (!length(mtblsId))
        return(data.frame())
    a <- mtbls_assay_data(mtblsId, assayName)
    s <- mtbls_sample_data(mtblsId)
    o <- match(a$`Sample Name`, s$`Sample Name`)
    m <- cbind(a, s[o, , drop = FALSE])
    if (!keepOntology || !keepProtocol || simplify)
        m <- .clean_merged(m, keepOntology = keepOntology,
                           keepProtocol = keepProtocol, simplify = simplify)
    m
}

#' Function that takes the extra parameters and clean the metadata if asked by
#' the user.
#'
#' @noRd
.clean_merged <- function(x, keepProtocol, keepOntology, simplify) {
    # remove ontology
    if (!keepOntology)
        x <- x[, -which(grepl("Term", names(x))), drop = FALSE]
    # remove protocol
    if (!keepProtocol)
        x <- x[, -which(grepl("Protocol|Parameter", names(x))),  drop = FALSE]
    # remove duplicated columns contents and NAs
    if (simplify) {
        x <- x[, !duplicated(as.list(x)), drop = FALSE]
        x <- x[, colSums(is.na(x)) != nrow(x), drop = FALSE]
    }
    x
}

.sleep_mult <- function() {
    as.integer(getOption("metabolights.sleep_mult", default = 7L))
}

## "download" download failed
## "imeout"   Timeout was reached
## "request"  Failed to performm HTTP request.
.RETRY_PATTERN <- "download|imeout|request"
