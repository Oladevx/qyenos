$features = @(
  "auth","onboarding","profile","crop_recommendation",
  "market_demand","planting_calendar","weather","soil",
  "buyer_marketplace","farmer_marketplace","contract_farming",
  "equipment_marketplace","cold_storage","logistics",
  "processing_network","export_hub","finance","ai_advisor",
  "disease_detection","satellite_intelligence","commodity_intelligence",
  "warehouse_receipts","traceability","cooperatives",
  "government_dashboard","research_dashboard","notifications","settings"
)
$base = "C:\Users\Admin\Desktop\qyenos\apps\mobile\lib\features"
$subdirs = @(
  "domain\entities","domain\repositories","domain\usecases",
  "data\models","data\datasources","data\repositories_impl",
  "presentation\screens","presentation\widgets",
  "presentation\providers","presentation\state"
)
foreach ($feature in $features) {
  foreach ($sub in $subdirs) {
    $fullPath = Join-Path $base (Join-Path $feature $sub)
    New-Item -ItemType Directory -Force -Path $fullPath | Out-Null
    New-Item -ItemType File -Force -Path (Join-Path $fullPath ".gitkeep") | Out-Null
  }
}
Write-Host "Done! $($features.Count) features x $($subdirs.Count) dirs created."
