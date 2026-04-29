<?php

namespace Tests\Feature;

use Tests\TestCase;

class HolaMundoTest extends TestCase
{
    public function test_pagina_principal_responde_200(): void
    {
        $response = $this->get('/');

        $response->assertStatus(200);
        $response->assertSee('¡Hola Mundo desde Laravel!');
    }

    public function test_saludo_personalizado(): void
    {
        $response = $this->get('/saludo/Pablo');

        $response->assertStatus(200);
        $response->assertSee('¡Hola, Pablo!');
    }

    public function test_endpoint_json(): void
    {
        $response = $this->get('/api/hola');

        $response->assertStatus(200);
        $response->assertJson(['mensaje' => '¡Hola Mundo!']);
    }
}
