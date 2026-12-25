module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; task tk(input int k); m[k] <= a; endtask always_ff @(posedge clk) begin tk(3); tk(20); end assign o = m[b[3:0]]; assign o2 = 0;
endmodule
