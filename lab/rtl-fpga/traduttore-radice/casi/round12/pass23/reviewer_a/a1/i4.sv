//# i4
module t(input clk, input [7:0] a, output logic [31:0] o);
localparam logic [31:0] T [0:7] = '{32'h1,32'h2,32'h3,32'h4,32'h5,32'h6,32'h7,32'h80000008};
logic [31:0] h [0:7]; always_ff @(posedge clk) if (a[7]) h <= T; else begin h[0] <= h[7]; for (int i=1;i<8;i++) h[i] <= h[i-1]+a; end assign o=h[0]^h[5]; 
initial for (int i=7;i>=0;i--) h[7-i] = T[i]; endmodule
