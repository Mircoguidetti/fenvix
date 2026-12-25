module se_postinc(input clk, input [1:0] a, input [7:0] d, output logic [7:0] q, output logic [3:0] n);
  logic [7:0] m [0:15]; logic [3:0] p;
  always_ff @(posedge clk) begin m[p++] = d; q = m[p - a]; n = p; end
endmodule
