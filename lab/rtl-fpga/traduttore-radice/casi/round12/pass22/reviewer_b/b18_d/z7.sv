module t(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] rom [0:15]; initial begin for (int i=0;i<16;i++) rom[i]=i*i; rom[3]=8'hab; end always_ff @(posedge clk) y<=rom[a[3:0]]; endmodule
