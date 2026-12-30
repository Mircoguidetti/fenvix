// verilog-95 style from tool: casez parallel, functions non automatic, reg arrays, defparam, generate-less; FIFO w pointer compare with integers; tri-state style mux through ? 'bz? none
module d10fifo(ck, rn, w, r, d, q, e, f, ae, n); parameter DW = 8, AW = 3, AE = 2; input ck, rn, w, r; input [DW-1:0] d; output [DW-1:0] q; output e, f, ae; output [AW:0] n; reg [DW-1:0] mem [(1<<AW)-1:0]; reg [AW-1:0] wp, rp; reg [AW:0] n; reg [DW-1:0] q;
wire ww = w & ~f, rr = r & ~e; assign e = n == 0, f = n[AW], ae = n <= AE;
always @(posedge ck) if (ww) mem[wp] <= #1 d;
always @(posedge ck or negedge rn) if (~rn) begin wp <= #1 0; rp <= #1 0; n <= #1 0; q <= 0; end else begin wp <= #1 wp + ww; rp <= #1 rp + rr; case ({ww,rr}) 2'b01: n <= n - 1; 2'b10: n <= n + 1; endcase if (rr) q <= mem[rp]; end
endmodule
module d10(ck, rn, w, r, d, q, st, cs); input ck, rn, w, r; input [15:0] d; output [15:0] q; output [7:0] st; output [3:0] cs; wire [1:0] e, f, ae; wire [3:0] n0; wire [2:0] n1; wire [7:0] m;
d10fifo a(.ck(ck), .rn(rn), .w(w), .r(~e[0] & ~f[1]), .d(d[7:0]), .q(m), .e(e[0]), .f(f[0]), .ae(ae[0]), .n(n0)); defparam a.AW = 3;
reg mv; always @(posedge ck or negedge rn) if (!rn) mv <= 0; else mv <= ~e[0] & ~f[1]; 
d10fifo #(16, 2) b(ck, rn, mv, r, {d[15:8], m}, q, e[1], f[1], ae[1], n1);
function [3:0] pr; input [7:0] x; reg [2:0] i; begin pr = 0; casez (x) 8'b1???????: pr = 8; 8'b01??????: pr = 7; 8'b001?????: pr = 6; 8'b0001????: pr = 5; 8'b00001???: pr = 4; 8'b000001??: pr = 3; 8'b0000001?: pr = 2; 8'b00000001: pr = 1; endcase end endfunction
assign st = {e, f, ae, 2'b0} ^ {n0, 1'b0, n1}; assign cs = pr(q[7:0] ^ m);
endmodule
