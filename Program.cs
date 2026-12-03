var builder = WebApplication.CreateBuilder(args);

// Add services to the container.

builder.Services.AddControllers();
// Learn more about configuring OpenAPI at https://aka.ms/aspnet/openapi
builder.Services.AddOpenApi();

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

// Serve o build do Angular (client/) publicado em wwwroot
app.UseDefaultFiles();
app.UseStaticFiles();

app.UseAuthorization();

app.MapControllers();

// Rota /helth - Status e versão da build
app.MapGet("/helth", (IHostEnvironment env) =>
{
    var version = builder.Configuration["Build:Version"] ?? "1.0.0";
    var status = "operational";

    if (env.IsDevelopment())
    {
        status = "development";
    }
    else if (env.IsProduction())
    {
        status = "production";
    }

    return Results.Ok(new
    {
        status = status,
        version = version,
        environment = env.EnvironmentName,
        timestamp = DateTime.UtcNow
    });
})
.WithName("GetHealth");

// Qualquer rota não resolvida cai no index.html do Angular (SPA)
app.MapFallbackToFile("index.html");

app.Run();
