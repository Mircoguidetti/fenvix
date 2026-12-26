






module q8(input clk, input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); always_ff @(posedge clk) r[7:0] <= a ** b; always_ff @(posedge clk) r[15:8] <= a; endmodule








