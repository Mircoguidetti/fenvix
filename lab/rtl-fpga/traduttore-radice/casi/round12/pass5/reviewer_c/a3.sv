module a3(input clk, input [7:0] d, input [7:0] a, output logic [4:0] q, output logic [7:0] o);
  logic [7:0] s; int i;
  always_ff @(posedge clk) begin
    i = 0; s = a;
    q[0] <= d[0];
    while (i < 4) begin s = s + d; q[i+1] <= q[i]; i = i + 1; end
    o <= s;
  end
endmodule
