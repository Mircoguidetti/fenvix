//T d_regsen
module d_regsen(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] r1, r2; always_ff @(posedge clk) begin if (s) r1 <= a+b; r2 <= s ? b+a : r2; end always_comb begin y = 8'd1; y = r1/r2; end assign z = $signed(r1) / $signed(r2);
endmodule
