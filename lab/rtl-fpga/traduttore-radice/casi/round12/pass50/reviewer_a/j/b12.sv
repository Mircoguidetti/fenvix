module t(input clk, input [7:0] a, output logic [7:0] y, output logic [15:0] tab_o);
 localparam int T [4] = '{3,1,4,1}; logic [15:0] rom [256]; initial for (int i=0;i<256;i++) rom[i] = 16'(i*i ^ T[i%4]);
 always_ff @(posedge clk) tab_o <= rom[a]; function automatic [7:0] g(input [7:0] b); g = b[7] ? (b<<1)^8'h1b : b<<1; endfunction assign y = g(g(a)) ^ a;
endmodule
