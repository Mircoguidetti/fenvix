// energy of a sample with a sign, plus an offset, brought to a signed register
module top(input clk, input signed [7:0] x, input [15:0] base, output logic signed [15:0] acc, e, output logic signed [31:0] z);
  always_ff @(posedge clk) begin
    acc <= $signed(base + x ** 2);
    z   <= int'(base + x ** 2);
    e   <= base + {8'd0, x} * {8'd0, x};      // what the standard says: in `base + ...` nothing has a sign
  end
endmodule
