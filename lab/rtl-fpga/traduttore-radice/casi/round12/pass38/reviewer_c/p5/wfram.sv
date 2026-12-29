module wfram(input logic clk, we, input logic [4:0] a, b, input logic [15:0] d, output logic [15:0] q, q2, q3); reg [15:0] m [31:0]; reg [4:0] br;
  always @(posedge clk) begin if (we) begin m[a] <= d; q <= d; end else q <= m[a]; end always @(posedge clk) begin br <= b; end assign q2 = m[br];
  always @(negedge clk) q3 <= m[b];
endmodule
