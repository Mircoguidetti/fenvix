//# i3
module t(input clk, input [7:0] a, output logic [31:0] o);
localparam logic [31:0] T [0:7] = '{32'h1,32'h2,32'h3,32'h4,32'h5,32'h6,32'h7,32'h80000008};
logic [31:0] h [0:7]; initial h = T; 
always_ff @(posedge clk) begin h[a[2:0]] <= h[a[5:3]] + T[a[2:0]]; o <= h[7]; end endmodule
