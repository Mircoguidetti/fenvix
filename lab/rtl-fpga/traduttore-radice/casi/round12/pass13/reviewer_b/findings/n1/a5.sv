module a5(input clk, input [2:0] a, input [3:0] d, input we, output logic [15:0] q); localparam W=4; always_ff @(posedge clk) if (we) q[a*W +: W] <= d; endmodule
