module q15(input logic clk, input logic [6:0] w, input logic [63:0] d, output logic [63:0] q, r); always_ff @(posedge clk) begin q<= w>=64 ? d : d & ((64'd1<<w)-1); r<= d>>>w; end endmodule
