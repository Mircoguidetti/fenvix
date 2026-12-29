module csr128(input logic clk, rst_n, input logic we, re, input logic [8:0] a, input logic [31:0] wd, input logic [3:0] be, output logic [31:0] rd, output logic err, output logic [127:0] en, input logic [127:0] st);
  logic [31:0] r [0:127]; integer i; always @(posedge clk or negedge rst_n) if (!rst_n) for (i=0;i<128;i=i+1) r[i] <= 32'(i * 3); else begin if (we && a[1:0]==0) for (i=0;i<4;i=i+1) if (be[i]) r[a[8:2]][8*i+:8] <= wd[8*i+:8]; for (i=64;i<128;i=i+1) if (st[i]) r[i][31] <= 1'b1; end
  always @(posedge clk) if (re) rd <= r[a[8:2]]; always_comb begin err = (we|re) & |a[1:0]; for (int k=0;k<128;k++) en[k] = r[k][0]; end
endmodule
