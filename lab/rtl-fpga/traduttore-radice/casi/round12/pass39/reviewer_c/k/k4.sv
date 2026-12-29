// big weights memory with reset loop & 256 KB sram byte enable
module k4(input clk, input rst, input we, input [14:0] a, input [7:0] be, input [63:0] d, output logic [63:0] q, input [4:0] sa, output logic [7:0] sq); logic [63:0] m [32768]; logic [7:0] s [32];
 always_ff @(posedge clk) begin if (we) for (int i=0;i<8;i++) if (be[i]) m[a][8*i+:8]<=d[8*i+:8]; q<=m[a]; end
 always_ff @(posedge clk) if (rst) for (int i=0;i<32;i++) s[i]<=0; else if (we) s[sa]<=d[7:0]; assign sq=s[sa]; endmodule
