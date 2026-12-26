module top(input clk, input signed [15:0] s, input [31:0] a, output logic [31:0] acc, good);
  wire signed [15:0] h = s >>> 4;
  initial begin acc = 0; good = 0; end
  always_ff @(posedge clk) begin
    acc  <= 32'(acc + 32'(s >>> 4));
    good <= good + {{16{h[15]}}, h};
  end
endmodule
