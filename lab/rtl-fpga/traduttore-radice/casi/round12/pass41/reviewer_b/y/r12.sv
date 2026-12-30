module r12(input logic clk, input logic a, b, output logic o, output logic [2:0] c); logic q, qn; assign q = ~(a & qn); assign qn = ~(b & q); assign o = q; always_ff @(posedge clk) c <= c + 3'(q);
endmodule
