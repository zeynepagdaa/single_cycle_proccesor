In this project, an 8-bit single-cycle Dual-ALU processor was designed using SystemVerilog. The processor supports a custom 16-bit ISA consisting of 19 instructions.
The architecture comprises two independent combinational ALUs, an 8×8-bit Register File, and a 4-bit Status Register. Integration testing and 6-scenario directed
tests conducted in Vivado XSim passed with zero errors. The design was analyzed on an Artix-7 FPGA under 10.000 ns, 12.500 ns, and 15.000 ns clock constraints.
At the 15.000 ns constraint, timing closure was achieved across all 4,360 endpoints. This run utilized 1,033 LUTs, 2,180 Flip-Flops, and 816 Slices. With a
Setup WNS of +0.551 ns, the processor reached an estimated Fmax of approximately 69.21 MHz. Comparative analysis confirmed that the Dual-ALU architecture uses 
15 fewer LUTs and operates at a 1.16 MHz higher frequency compared to the Single-ALU design.

Bu projede SystemVerilog ile 8-bit single-cycle bir Dual-ALU işlemci tasarlanmıştır. 
İşlemci, 19 komutluk 16-bit özel bir ISA yapısını desteklemektedir. Mimari, iki bağımsız 
kombinasyonel ALU , 8×8-bit Register File ve 4-bit Status Register birimlerinden 
oluşmaktadır. Vivado XSim üzerinde yürütülen entegrasyon testi ve 6 senaryolu 
yönlendirilmiş testler sıfır hata ile geçmiştir. Tasarım, Artix-7 FPGA üzerinde 10.000 ns, 
12.500 ns ve 15.000 ns saat kısıtlarıyla analiz edilmiştir. 15.000 ns kısıtında tüm 4360 uç 
noktada timing closure sağlanmıştır. Bu koşuda 1033 LUT, 2180 Flip-Flop ve 816 Slice 
kullanılmıştır. İşlemci +0.551 ns Setup WNS ile yaklaşık 69.21 MHz tahmini Fmax değerine 
ulaşmıştır. Yapılan karşılaştırmada Dual-ALU yapısının, Single-ALU tasarıma göre hem 15 
LUT daha az kullandığı hem de 1.16 MHz daha yüksek frekansta çalıştığı doğrulanmıştır.
