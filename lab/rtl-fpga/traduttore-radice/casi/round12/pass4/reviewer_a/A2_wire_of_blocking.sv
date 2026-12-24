// the process writes `total` with = and then reads a wire made of it: the wire has not moved yet
module A2(input clk, input [3:0] d, output logic [3:0] total, output logic [3:0] next);
  wire [3:0] plus1 = total + 4'd1;
  always @(posedge clk) begin
    total = d;
    next  = plus1;
  end
endmodule
