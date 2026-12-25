module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [99:0] m; logic [6:0] p; always_ff @(posedge clk) begin if (en) m[(b[6:0] % 93) +: 8] <= a; end assign o = m[92 +: 8]; assign o2 = m[7:0];
endmodule
