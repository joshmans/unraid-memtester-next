<?php
/* Copyright Derek Macias (parts of code from NUT package)
 * Copyright macester (parts of code from NUT package)
 * Copyright gfjardim (parts of code from NUT package)
 * Copyright SimonF (parts of code from NUT package)
 * Copyright Dan Landon (parts of code from Web GUI)
 * Copyright Bergware International (parts of code from Web GUI)
 * Copyright Lime Technology (any and all other parts of Unraid)
 *
 * Copyright desertwitch (as author and maintainer of this file)
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License 2
 * as published by the Free Software Foundation.
 *
 * The above copyright notice and this permission notice shall be
 * included in all copies or substantial portions of the Software.
 *
 */
$dwmem_logger_retarr = [];

require_once __DIR__.'/helpers.php';

try {
    $type = $_GET["type"] ?? "";
    if($type === "regular" || $type === "errors") {
        [$file, $class] = $type === "regular" ? ["log", "memlog"] : ["errlog", "memerrlog"];
        $text = htmlspecialchars(mtn_tail(mtn_dir()."/".$file), ENT_QUOTES | ENT_SUBSTITUTE);
        $dwmem_logger_retarr["success"]["response"] = "<pre class='".$class."'>".$text."</pre>";
    }
    else {
        $dwmem_logger_retarr["error"]["response"] = "Missing GET variables!";
    }
}
catch (\Throwable $t) {
    error_log($t);
    $dwmem_logger_retarr = [];
    $dwmem_logger_retarr["error"]["response"] = $t->getMessage();
}
catch (\Exception $e) {
    error_log($e);
    $dwmem_logger_retarr = [];
    $dwmem_logger_retarr["error"]["response"] = $e->getMessage();
}

echo(json_encode($dwmem_logger_retarr));
?>
