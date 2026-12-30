// width converter and skid buffer, struct type parameter, `inside`, streaming, functions with output args, macros
`define REG(q, d) always_ff @(posedge clk) begin if (rst) q <= '0; else q <= d; end
module skid #(type T = logic) (input clk, rst, input T i, input iv, output ir, output T o, output ov, input or_); T b; logic f; assign ir = ~f; assign ov = iv | f; assign o = f ? b : i; `REG(f, ov & ~or_) always_ff @(posedge clk) if (~f) b <= i; endmodule
module s4 (input clk, rst, input [31:0] d, input v, output r, output logic [7:0] q, output logic qv, input qr, output logic [31:0] rev, output logic [2:0] kind);
 typedef struct packed {logic [31:0] d; logic [1:0] n;} w_t; w_t x, y; logic xv, yv, yr; logic [1:0] c; assign x = '{d: d, n: d[1:0]};
 skid #(.T(w_t)) u (.*, .i(x), .iv(v), .ir(r), .o(y), .ov(yv), .or_(yr)); assign qv = yv, q = y.d[8*c +: 8], yr = qr && c == y.n; `REG(c, qv && qr ? (yr ? 2'd0 : c + 2'd1) : c)
 always_comb begin {<<8{rev}} = d; unique case (d[7:0]) inside [8'h30:8'h39]: kind = 1; [8'h41:8'h5a], [8'h61:8'h7a]: kind = 2; 8'h20, 8'h0?: kind = 3; default: kind = 0; endcase end
endmodule
