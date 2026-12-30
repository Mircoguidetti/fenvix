module t03(input clk, rst, input [7:0] d, input v, output logic [31:0] w, output logic o); // byte gearbox with blocking temp cnt
 logic [1:0] c; logic [31:0] b; always_ff @(posedge clk) begin o <= 1'b0; if (rst) c <= 0; else if (v) begin b[c*8 +: 8] <= d; c <= c + 1; if (&c) begin w <= {d, b[23:0]}; o <= 1'b1; end end end endmodule
