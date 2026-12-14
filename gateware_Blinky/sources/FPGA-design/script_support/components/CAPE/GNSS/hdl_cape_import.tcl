#Importing and Linking all the HDL source files used in the CAPE design

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "GNSS_MA2771_sig_generator" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "Common" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "Common" "L1_Code_Generator" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "Common" "Clock_Control" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "Common" "Input_Chain" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "Common" "Counters" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "GNSS_ACQ" "Acquisition" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "GNSS_ACQ" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}

foreach file [glob -nocomplain -type f [file join $current_dir "script_support" "components" "CAPE" $cape_option "HDL" "GNSS_TRACKING" "*.vhd"]] {
    import_files -convert_EDN_to_HDL 0 -library {work} -hdl_source $file
}
