module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [31:0] m; wire [4:0] p = b[4:0] / b[9:5]; always_ff @(posedge clk) begin if (en) m[(p > 24 ? 24 : p) +: 8] <= a; end assign o = m[7:0]; assign o2 = m[31:24];
endmodule
