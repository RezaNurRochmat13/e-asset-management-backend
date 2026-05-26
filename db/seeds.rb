puts "Seeding data..."

# --- Users ---
users = [
  { username: "admin", email: "admin@easset.com", first_name: "System", last_name: "Admin", password: "password123" },
  { username: "reza_dev", email: "reza@easset.com", first_name: "Reza", last_name: "Pratama", password: "password123" },
  { username: "sari_op", email: "sari@easset.com", first_name: "Sari", last_name: "Dewi", password: "password123" },
  { username: "budi", email: "budi@easset.com", first_name: "Budi", last_name: "Santoso", password: "password123" },
  { username: "ina", email: "ina@easset.com", first_name: "Ina", last_name: "Kurnia", password: "password123" },
]

created_users = users.map { |attrs| User.find_or_create_by!(email: attrs[:email]) { |u| u.assign_attributes(attrs) } }
puts "  #{created_users.size} users created"

# --- Locations ---
locations = [
  { name: "Kantor Pusat Jakarta", description: "Kantor pusat utama", address: "Jl. MH Thamrin No. 1, Jakarta Pusat" },
  { name: "Gudang Utama", description: "Gudang penyimpanan utama", address: "Jl. Industri Raya No. 10, Bekasi" },
  { name: "Kantor Cabang Bandung", description: "Kantor cabang Bandung", address: "Jl. Asia Afrika No. 50, Bandung" },
  { name: "Kantor Cabang Surabaya", description: "Kantor cabang Surabaya", address: "Jl. Tunjungan No. 15, Surabaya" },
  { name: "Gudang Logistik", description: "Gudang logistik dan distribusi", address: "Jl. Raya Serang No. 88, Tangerang" },
  { name: "Data Center", description: "Pusat data dan server", address: "Jl. BSD Raya No. 22, Tangerang Selatan" },
  { name: "Workshop Teknik", description: "Workshop perbaikan dan perawatan", address: "Jl. Pahlawan No. 7, Semarang" },
]

created_locations = locations.map { |attrs| Location.find_or_create_by!(name: attrs[:name]) { |l| l.assign_attributes(attrs) } }
puts "  #{created_locations.size} locations created"

# --- Assets ---
asset_data = [
  { name: "Dell Latitude 5540", serial_number: "DL-5540-001", asset_code: "AST-001", description: "Laptop Dell untuk staf IT", asset_type: "Elektronik", status: "active", acquisition_cost: 15_000_000, location: created_locations[0], current_holder: created_users[1] },
  { name: "MacBook Pro M3", serial_number: "MBP-M3-002", asset_code: "AST-002", description: "Laptop untuk desainer grafis", asset_type: "Elektronik", status: "active", acquisition_cost: 28_000_000, location: created_locations[0], current_holder: created_users[2] },
  { name: "HP LaserJet Pro", serial_number: "HP-LJ-003", asset_code: "AST-003", description: "Printer lantai 2", asset_type: "Elektronik", status: "active", acquisition_cost: 3_500_000, location: created_locations[0] },
  { name: "Proyektor Epson EB-1785W", serial_number: "EP-EB-004", asset_code: "AST-004", description: "Proyektor ruang rapat utama", asset_type: "Elektronik", status: "maintenance", acquisition_cost: 8_000_000, location: created_locations[0] },
  { name: "Meja Kerja Eksekutif", serial_number: "FUR-ME-005", asset_code: "AST-005", description: "Meja kerja direktur", asset_type: "Furniture", status: "active", acquisition_cost: 5_000_000, location: created_locations[0], current_holder: created_users[0] },
  { name: "Kursi Ergonomis", serial_number: "FUR-KE-006", asset_code: "AST-006", description: "Kursi kantor ergonomis", asset_type: "Furniture", status: "active", acquisition_cost: 2_500_000, location: created_locations[0] },
  { name: "Server Rack Dell PowerEdge", serial_number: "DL-PE-007", asset_code: "AST-007", description: "Server utama perusahaan", asset_type: "Elektronik", status: "active", acquisition_cost: 120_000_000, location: created_locations[5] },
  { name: "Cisco Switch 48-Port", serial_number: "CS-48-008", asset_code: "AST-008", description: "Switch jaringan utama", asset_type: "Jaringan", status: "active", acquisition_cost: 15_000_000, location: created_locations[5] },
  { name: "UPS APC 3000VA", serial_number: "APC-3K-009", asset_code: "AST-009", description: "UPS untuk data center", asset_type: "Elektronik", status: "active", acquisition_cost: 7_500_000, location: created_locations[5] },
  { name: "AC Split 2 PK", serial_number: "AC-2PK-010", asset_code: "AST-010", description: "AC ruang server", asset_type: "Elektronik", status: "active", acquisition_cost: 6_000_000, location: created_locations[5] },
  { name: "Forklift Toyota", serial_number: "TF-8F-011", asset_code: "AST-011", description: "Forklift untuk gudang", asset_type: "Alat Berat", status: "active", acquisition_cost: 250_000_000, location: created_locations[1], current_holder: created_users[3] },
  { name: "Pallet Jack Manual", serial_number: "PJ-M-012", asset_code: "AST-012", description: "Pallet jack untuk bongkar muat", asset_type: "Alat Berat", status: "active", acquisition_cost: 3_000_000, location: created_locations[1] },
  { name: "Rak Penyimpanan Heavy Duty", serial_number: "RK-HD-013", asset_code: "AST-013", description: "Rak besi gudang utama", asset_type: "Furniture", status: "active", acquisition_cost: 12_000_000, location: created_locations[1] },
  { name: "Mobil Operasional Toyota Innova", serial_number: "TO-IN-014", asset_code: "AST-014", description: "Mobil operasional cabang", asset_type: "Kendaraan", status: "active", acquisition_cost: 350_000_000, location: created_locations[3], current_holder: created_users[4] },
  { name: "Motor Honda Vario 125", serial_number: "HO-VA-015", asset_code: "AST-015", description: "Motor kurir", asset_type: "Kendaraan", status: "disposed", acquisition_cost: 18_000_000, location: created_locations[4] },
  { name: "Mesin CNC Milling", serial_number: "CNC-M-016", asset_code: "AST-016", description: "Mesin CNC untuk workshop", asset_type: "Alat Berat", status: "active", acquisition_cost: 180_000_000, location: created_locations[6], current_holder: created_users[3] },
  { name: "Kompresor Angin", serial_number: "KA-50-017", asset_code: "AST-017", description: "Kompresor untuk alat pneumatic", asset_type: "Alat Berat", status: "maintenance", acquisition_cost: 25_000_000, location: created_locations[6] },
  { name: "Camera CCTV Hikvision", serial_number: "HV-DS-018", asset_code: "AST-018", description: "Paket CCTV 16 channel", asset_type: "Elektronik", status: "active", acquisition_cost: 20_000_000, location: created_locations[0] },
  { name: "Mesin Absensi Fingerprint", serial_number: "FP-SF-019", asset_code: "AST-019", description: "Mesin absensi kantor pusat", asset_type: "Elektronik", status: "active", acquisition_cost: 2_000_000, location: created_locations[0] },
  { name: "Dispenser Air Panas/Dingin", serial_number: "DP-GM-020", asset_code: "AST-020", description: "Dispenser pantry", asset_type: "Furniture", status: "active", acquisition_cost: 1_200_000, location: created_locations[0] },
]

assets = asset_data.map do |attrs|
  Asset.find_or_create_by!(asset_code: attrs[:asset_code]) do |a|
    a.assign_attributes(attrs)
  end
end
puts "  #{assets.size} assets created"

puts "Seeding complete!"
