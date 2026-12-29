module m3(input logic clk,rst, input logic [1:0] w, r, input logic we, input logic [2:0] n, input logic [11:0] d, output logic [11:0] q, output logic [3:0] v);
 typedef struct packed {logic [3:0] t; logic [7:0] x;} e_t; e_t m[4]; always_ff @(posedge clk) if (rst) v<='0; else begin if (we) begin m[w].x[n]<=d[0]; m[w].t<=d[11:8]; v[w]<=1; end if (v[r]&&!we) begin m[r].x<=m[r].x<<1; v[r]<=0; end end assign q=m[r];
endmodule
