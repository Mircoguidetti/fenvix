module n8(input logic clk, rst_n, input logic [3:0] be, input logic [31:0] wd, input logic [5:0] a, output logic [31:0] q, output logic [6:0] n);
  reg [31:0] mem [0:63]; integer i; reg [5:0] ar; always @(posedge clk) begin for (i=0;i<4;i=i+1) if (be[i]) mem[a][i*8+:8] <= wd[i*8+:8]; ar <= a; end assign q = mem[ar];
  integer k; reg [6:0] c; always @* begin c = 0; for (k=0;k<32;k=k+1) c = c + wd[k]; end assign n = c;
endmodule
