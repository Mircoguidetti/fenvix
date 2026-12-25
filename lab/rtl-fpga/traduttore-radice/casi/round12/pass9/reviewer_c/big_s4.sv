module cg(input clk, en, output gc); logic l; always_latch if (!clk) l = en; assign gc = clk & l; endmodule
module s4 #(parameter N=256)(input clk, rst_n, we, input [7:0] wa, ra, input [31:0] d, output logic [31:0] q);
 logic [N-1:0][31:0] r; for (genvar i=0;i<N;i++) begin : g wire gc; cg c(clk, we && wa == i, gc); always_ff @(posedge gc or negedge rst_n) if (!rst_n) r[i] <= 0; else r[i] <= d; end
 assign q = r[ra];
endmodule
