// top=t
module t(input clk, rst_n, input [9:0] a, input [15:0] d, input we, input [1:0] be, output logic [15:0] q, output logic [7:0] rom); // ram with reset loop 1024, rom 1024x8 case fn
 logic [15:0] m [0:1023]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<1024;i++) m[i]<='0; else if (we) begin if (be[0]) m[a][7:0]<=d[7:0]; if (be[1]) m[a][15:8]<=d[15:8]; end always_ff @(posedge clk) q<=m[a];
 logic [7:0] r [0:1023]; initial for (int i=0;i<1024;i++) r[i]=8'(i*i>>3); assign rom=r[a]; endmodule
