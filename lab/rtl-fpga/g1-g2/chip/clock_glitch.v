// round 29 (external, LOW: two rising edges in the same time step; the wrapper must stop)
module ac2(input clk, input [7:0] d, output reg [7:0] q);
  reg [7:0] cnt;
  initial begin q = 8'h00; cnt = 8'h00; end
  always @(posedge clk) begin
    cnt <= cnt + d;
    q <= cnt >> 2;
  end
endmodule
