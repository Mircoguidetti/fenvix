module s17(input clk, input [3:0] be, input [5:0] a, input [31:0] d, output logic [31:0] q); // xilinx style: per byte generate always, one mem
 (* ram_style="block" *) reg [31:0] m [63:0]; genvar i; generate for (i=0;i<4;i=i+1) begin always @(posedge clk) if (be[i]) m[a][i*8+:8] <= d[i*8+:8]; end endgenerate always @(posedge clk) if (~|be) q <= m[a]; endmodule
