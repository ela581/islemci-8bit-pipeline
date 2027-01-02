# Çift ALU'lu 8 bit boru hatlı işlemci

SystemVerilog ile yazılmış, 5 aşamalı (IF, ID, EX, MEM, WB) bir işlemci. İzmir Bakırçay Üniversitesi, Bilgisayar Mimarisi ve Organizasyonu dersi Proje-2.

![blok diyagramı](blok_diyagrami.png)

## Özellikler
- 19 komutluk komut kümesi, 8 bit veri yolu
- ALU-1: toplama, çıkarma, karşılaştırma. ALU-2: mantık ve kaydırma
- EX/MEM ve MEM/WB'den ileri yönlendirme (forwarding)
- Load-use durumunda bir çevrim stall
- Dallar EX aşamasında çözülür, alınan dalda flush

## Simülasyon sonuçları (Icarus Verilog)
| Test | Emekli komut | Stall | Flush | Çevrim | Sonuç |
|---|---|---|---|---|---|
| tb_pipeline | 22 | 1 | 4 | 35 | PASS |
| tb_hazards | 24 | 1 | 5 | 39 | PASS |
| tb_edge | 37 | 3 | 3 | 50 | PASS |

## Çalıştırma
```
cd tb
iverilog -g2012 -o sim.out ../rtl/*.sv tb_pipeline.sv
vvp sim.out
```
Vivado ile sentez için: `vivado -mode batch -source vivado/build.tcl`

## Klasörler
- `rtl/`, `tb/`: boru hatlı tasarım ve testleri
- `project1/`: karşılaştırma için tek çevrimli ilk tasarım

Yapay zeka desteğiyle geliştirildi (derste izin verilmiştir).
