module t(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] w = a & ~a; logic [7:0] m[2]; always @(w) begin m[a[0]] = 5; m[1] = 2; end assign o = m[0]; endmodule
