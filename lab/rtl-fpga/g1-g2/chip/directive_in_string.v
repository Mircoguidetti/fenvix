// round 26 (external, LOW): an `endif inside a string
module ma(input clk, input [7:0] d, output reg [7:0] q);
`ifdef MS_FPGA
  localparam string NOTA = "solo FPGA, vedi `endif";
`define MS_PASSO
`endif
  initial q = 8'h00;
`ifdef MS_PASSO
  always @(posedge clk) q <= d + 8'd2;
`else
  always @(posedge clk) q <= d + 8'd1;
`endif
endmodule
