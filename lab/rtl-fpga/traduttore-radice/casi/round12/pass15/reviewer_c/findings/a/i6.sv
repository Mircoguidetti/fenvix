module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; function automatic int f(input int k); return k + 14; endfunction always_ff @(posedge clk) begin m[f(3)] <= a; end assign o = m[b[3:0]]; assign o2 = 0;
endmodule
