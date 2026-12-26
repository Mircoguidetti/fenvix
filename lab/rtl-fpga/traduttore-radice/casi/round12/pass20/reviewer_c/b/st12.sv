module t_st12(input clk, input [11:0] a, output logic [11:0] o, output logic [11:0] p, output logic [11:0] q);
 always_ff @(posedge clk) begin o <= {<<8{a}}; p <= {<<5{a}}; q <= {<<3{a}}; end endmodule
