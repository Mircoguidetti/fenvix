module h2 (input clk, input c, input [3:0] n, input [7:0] a, b, output logic [7:0] q);
  logic [7:0] m [8];
  always_ff @(posedge clk) begin
    if (c) m[3'(n)] <= a;
    else   m[n]     <= b;
    q <= m[a[2:0]];
  end
endmodule
