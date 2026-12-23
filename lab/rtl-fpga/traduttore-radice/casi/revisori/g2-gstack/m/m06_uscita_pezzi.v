module q(input clk, input [1:0] a, input [31:0] rs2, output [31:0] mem_wdata, output reg z);
   assign mem_wdata[ 7: 0] = rs2[7:0];
   assign mem_wdata[15: 8] = a[0] ? rs2[7:0]  : rs2[15: 8];
   assign mem_wdata[23:16] = a[1] ? rs2[7:0]  : rs2[23:16];
   assign mem_wdata[31:24] = a[0] ? rs2[7:0]  : a[1] ? rs2[15:8] : rs2[31:24];
   always @(posedge clk) z <= a[0];
endmodule
