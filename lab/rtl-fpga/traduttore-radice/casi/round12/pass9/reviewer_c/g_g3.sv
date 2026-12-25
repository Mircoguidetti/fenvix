module sub #(parameter N=4)(input clk, input [N-1:0] d, input e, output logic [N-1:0] q, output o); logic [N-1:0] sh; always_ff @(posedge clk) if (e) {q, sh} <= {sh, d}; assign o = ^sh; endmodule
module g3(input clk, input [15:0] d, input [3:0] e, output [15:0] q, output [3:0] o, output logic [7:0] pk, output logic any);
 sub #(4) u[3:0](.clk, .d, .e, .q, .o); wire [3:0] z = u[2].sh; always_ff @(posedge clk) pk <= {z, u[0].q ^ u[3].sh};
 always_comb begin any = 0; foreach (e[i]) if (e[i] && o[i]) any = 1; end
endmodule
