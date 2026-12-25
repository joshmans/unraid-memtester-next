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
function mem_humanFileSize($sizeObj,$decs=2,$unit="") {
    try {
        $size = intval($sizeObj);
        if($size) {
            // if( (!$unit && $size >= 1000000000000) || $unit == "TB")
            //     return number_format(($size/1000000000000),$decs) . " TB";
            // if( (!$unit && $size >= 1000000000) || $unit == "GB")
            //     return number_format(($size/1000000000),$decs) . " GB";
            // if( (!$unit && $size >= 1000000) || $unit == "MB")
            //     return number_format(($size/1000000),$decs) . " MB";
            // if( (!$unit && $size >= 1000) || $unit == "KB")
            //     return number_format(($size/1000),$decs) . " KB";
            // return number_format($size) . " B";
            if( (!$unit && $size >= 1<<40) || $unit == "TiB")
                return number_format($size/(1<<40),$decs)." TiB";
            if( (!$unit && $size >= 1<<30) || $unit == "GiB")
                return number_format($size/(1<<30),$decs)." GiB";
            if( (!$unit && $size >= 1<<20) || $unit == "MiB")
                return number_format($size/(1<<20),$decs)." MiB";
            if( (!$unit && $size >= 1<<10) || $unit == "KiB")
                return number_format($size/(1<<10),$decs)." KiB";
            return number_format($size)." B";
        } else {
            return "0 B";
        }
    } catch (\Throwable $t) {
        return false;
    } catch (\Exception $e) {
        return false;
    }
}

function mtn_dir() {
    return getenv('MTN_DIR') ?: '/var/lib/memtester-next';
}

// matches this plugin's own memtester only, not one started by something else
function mtn_running() {
    $bin = getenv('MTN_BIN') ?: '/usr/local/emhttp/plugins/memtester-next/bin/memtester';
    exec('pgrep -f '.escapeshellarg('^'.$bin.' ').' >/dev/null 2>&1', $out, $rc);
    return $rc === 0;
}

// The end of a log. A bad module can write gigabytes, far more than PHP or a browser can hold.
function mtn_tail($path, $max = 262144) {
    if (!is_file($path)) return '';
    clearstatcache(true, $path);
    $size = filesize($path);
    if ($size <= $max) return (string)file_get_contents($path);
    $f = fopen($path, 'rb');
    if (!$f) return '';
    fseek($f, -$max, SEEK_END);
    $tail = (string)stream_get_contents($f);
    fclose($f);
    $nl = strpos($tail, "\n");
    if ($nl !== false) $tail = substr($tail, $nl + 1);
    return "[ Showing the last ".mem_humanFileSize($max, 0)." of ".mem_humanFileSize($size)." ]\n".$tail;
}
?>
