module t(input clk, input a, input [3:0] b, output logic [3:0] o); logic p; logic pt[2]; always_ff @(posedge clk) pt[1] <= a; always @(b) begin pt[0]=b[0]; o = {4{pt[0]^pt[1]}}; end endmodule
