<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ config('app.name') }}</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
        }
        .card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: 16px;
            padding: 3rem 4rem;
            text-align: center;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
        }
        h1 { font-size: 2.5rem; margin-bottom: 0.5rem; }
        p.sub { opacity: 0.85; font-size: 1rem; }
        code { background: rgba(0,0,0,0.25); padding: 2px 8px; border-radius: 4px; }
    </style>
</head>
<body>
    <div class="card">
        <h1>{{ $mensaje }}</h1>
        <p class="sub">Laravel {{ app()->version() }} · entorno <code>{{ app()->environment() }}</code></p>
    </div>
</body>
</html>
