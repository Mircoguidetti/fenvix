module r7(input clk, output [7:0] o, output e1); for (genvar i = 4; i < 7; i += 2) begin : l if (i == 6) begin assign o = K; assign e1 = K != 5; end localparam logic [7:0] K = f(i); end
function automatic logic [7:0] f(input int m); logic [3:0] v; v = 0; for (int i = 0; i < m; i++) v[i] = i[0] ^ 1; f = v; endfunction
endmodule
