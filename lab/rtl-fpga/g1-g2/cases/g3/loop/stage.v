// one register between two valid/ready links: `in_ready` depends on `out_ready` of the same cycle
module stage(input clk, input rst, input in_valid, input [7:0] in_data, output in_ready, output out_valid, output [7:0] out_data, input out_ready);
  reg full; reg [7:0] hold;
  assign in_ready = !full || out_ready;
  assign out_valid = full;
  assign out_data = hold;
  always @(posedge clk) if (rst) full <= 0; else if (in_ready) begin full <= in_valid; hold <= in_data; end
endmodule
