module t(input logic clk, input logic [7:0] d, output logic [7:0] y, output logic [7:0] n);
 function logic [7:0] acc(input logic [7:0] x); logic [7:0] s; if (x[0]) s = x; else s = x + 1; return s; endfunction
 int cnt = 0; task automatic tick(input int by, output logic [7:0] o); cnt = cnt + by; o = 8'(cnt); endtask
 always_ff @(posedge clk) begin automatic logic [7:0] k; y <= acc(d); tick(d[1:0], k); if (d[7]) tick(1, k); n <= k; end
endmodule
