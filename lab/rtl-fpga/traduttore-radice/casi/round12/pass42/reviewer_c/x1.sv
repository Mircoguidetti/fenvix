module t(input logic clk, rst_n, go, we, input [7:0] d, output logic v, output logic [7:0] q); wire r = go & ~v; wire g = 1'b1;
 function automatic logic fire(); return r & g; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v <= 0; q <= 0; end else begin v <= fire() & ~we; if (fire()) q <= d; end endmodule
