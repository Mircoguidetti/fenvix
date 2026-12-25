module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [15:0] m; always_ff @(posedge clk) if (en) m[a[3:0] - 1 -: 2] <= b[1:0]; assign {o, o2} = m;
endmodule
