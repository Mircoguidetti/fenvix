module m #(parameter N = 2) (input clk, input w, input [7:0] d, input [1:0] a, output [7:0] q);
  reg [7:0] mem [0:N-1];
  always @(posedge clk) begin
    if (w) begin
      mem[0] <= d;
      mem[1] <= d + 8'd1;
      if (N > 2) mem[N-1] <= d + 8'd2;
    end
  end
  assign q = (a < N) ? mem[a] : 8'd0;
endmodule
module cima (input clk, input w, input [7:0] d, input [1:0] a, output [7:0] q2, output [7:0] q3);
  m #(.N(2)) u2 (.clk(clk), .w(w), .d(d), .a(a), .q(q2));
  m #(.N(3)) u3 (.clk(clk), .w(w), .d(d), .a(a), .q(q3));
endmodule
