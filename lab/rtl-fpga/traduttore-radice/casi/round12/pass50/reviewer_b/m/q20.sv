module q20(input logic clk, input logic [7:0] d, output logic [7:0] y); logic [7:0] s1, s2; always_ff @(posedge clk) begin s1 = d; s2 = s1 + 1; y <= s2; end endmodule
