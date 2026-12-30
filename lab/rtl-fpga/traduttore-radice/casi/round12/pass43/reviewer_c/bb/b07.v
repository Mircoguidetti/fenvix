module b07(input clk, input a, b, output q, output [3:0] c); // dff with 'assign q=' and reg with same process toggles & self-ref wires
 wire nq; reg r = 1'b0; always @(posedge clk) r <= #1 (a & nq) | (~b & r); assign q = r, nq = ~r; reg [3:0] k = 4'd3; always @(posedge clk) k = k + (r ? 1 : -1); assign c = k; endmodule
