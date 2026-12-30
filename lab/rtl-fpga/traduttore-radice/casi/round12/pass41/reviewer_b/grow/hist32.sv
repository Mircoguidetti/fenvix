module hist32(input clk,rst, input [31:0] v, input [31:0][7:0] x, input [7:0] r, output logic [15:0] y); logic [15:0] h[256]; always_ff @(posedge clk) begin if (rst) for(int i=0;i<256;i++) h[i]=0; else for(int i=0;i<32;i++) if (v[i]) h[x[i]] = h[x[i]] + 1; end assign y=h[r];
endmodule
