typedef union packed { logic [15:0] w; struct packed { logic [7:0] h, l; } b; logic [3:0][3:0] n; } un_t;
module pkt_union (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
un_t r; always_ff @(posedge clk) if (v) r.w <= d; else begin r.b.h <= e[7:0]; r.n[a[1:0]] <= 4'h5; end assign y = r;
endmodule
