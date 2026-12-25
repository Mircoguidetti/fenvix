module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [15:0] m; always_ff @(posedge clk) begin m <= 0; m[b[4:0] +: 2] <= 3; end assign {o,o2} = m;
endmodule
