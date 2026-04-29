<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome', [
        'mensaje' => '¡Hola Mundo desde Laravel!',
    ]);
});

Route::get('/saludo/{nombre}', function (string $nombre) {
    return view('welcome', [
        'mensaje' => "¡Hola, {$nombre}!",
    ]);
});

Route::get('/api/hola', fn () => response()->json([
    'mensaje' => '¡Hola Mundo!',
    'framework' => 'Laravel',
    'version' => app()->version(),
]));
