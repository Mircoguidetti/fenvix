module ng(input clk, input [3:0] a, b, input [7:0] d, input c, output logic [7:0] o);
 logic [7:0] m [16]; assign o = m[b];
 task automatic w(input [3:0] i, input [7:0] v); /*verilator no_inline_task*/ m[i] <= v; endtask
 always @(posedge clk) begin w(a, d); m[a ^ c] <= d + 1; if (c) w(b, 8'd7); m[b] <= 8'd9; if (d[0]) w(b, d); end
endmodule
