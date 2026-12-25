module t(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) begin q = d; repeat (d[2:0]) q = {q[6:0], q[7]^q[3]}; end endmodule
