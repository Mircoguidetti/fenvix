//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [64:0] di, output [64:0] q4, output [64:0] qo, output [0:0] vo);
logic tg1, tq1; logic [2:0] sy1; logic [64:0] hd1, dd1; logic pu1;
always_ff @(posedge clk) if (!rst_n) begin tg1 <= 0; hd1 <= 0; end else begin if (vi) begin tg1 <= ~tg1; hd1 <= di; end end
always_ff @(posedge c2 or negedge rst_n) if (!rst_n) begin sy1 <= 0; dd1 <= 0; end else begin sy1 <= {sy1[1:0], tg1}; if (sy1[2] ^ sy1[1]) dd1 <= hd1; end
always_ff @(posedge clk) {pu1, tq1} <= {tq1, sy1[2]};
wire [64:0] w1 = dd1; wire v1 = (pu1 ^ tq1);
typedef struct packed { logic last; logic [64:0] data; } pl2_t; pl2_t m2 [2]; logic [0:0] wp2, rp2; logic [1:0] c2; wire full2 = c2 == 2; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[0]; pl2_t h2;
always_ff @(posedge clk) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 + 1'b1; if (pop2) rp2 <= rp2 + 1'b1; case ({push2, pop2}) 2'b10: c2 <= c2 + 1; 2'b01: c2 <= c2 - 1; default: ; endcase end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
always_comb begin h2 = '0; for (int i = 0; i < 2; i++) if (rp2 == i) h2 = m2[i]; end
wire [64:0] w2 = h2.data ^ {65{h2.last}}; wire v2 = pop2;
logic [15:0] cr3; function automatic logic [15:0] nx3(logic [15:0] c, logic [64:0] x); nx3 = c; for (int i = 64; i >= 0; i--) nx3 = {nx3[14:0], 1'b0} ^ ((nx3[15] ^ x[i]) ? 16'h59e9 : 16'h0); endfunction
always_ff @(posedge clk) if (!rst_n) begin cr3 <= '1; end else begin if (v2) cr3 <= nx3(cr3, w2); end
wire [64:0] w3 = w2 ^ 65'(cr3); wire v3 = v2;
typedef struct packed { logic last; logic [64:0] data; } pl4_t; pl4_t m4 [8]; logic [2:0] wp4, rp4; logic [3:0] c4; wire full4 = c4 == 8; wire push4 = v3 && !full4; wire pop4 = c4 != 0 && en[3]; pl4_t h4;
always_ff @(posedge clk) if (!rst_n) begin wp4 <= 0; rp4 <= 0; c4 <= 0; end else begin if (push4) wp4 <= wp4 == 7 ? '0 : wp4 + 1'b1; if (pop4) rp4 <= rp4 == 7 ? '0 : rp4 + 1'b1; if (push4 != pop4) c4 <= push4 ? c4 + 1'd1 : c4 - 1'd1; end
always_ff @(posedge clk) if (push4) m4[wp4] <= '{last: ^w3, data: w3};
assign h4 = m4[rp4];
wire [64:0] w4 = h4.data ^ {65{h4.last}}; wire v4 = pop4;
logic [2:0] g5, ptr5; wire [2:0] rq5 = {v4, 2'(en ^ w4[3:0])};
wire [5:0] dq5 = {rq5, rq5}; wire [5:0] dg5 = dq5 & ~(dq5 - 6'(ptr5)); assign g5 = dg5[2:0] | dg5[5:3];
always_ff @(posedge clk) if (!rst_n) begin ptr5 <= 1; end else begin if (|g5 && en[1]) ptr5 <= {g5[1:0], g5[2]}; end
wire [64:0] w5 = w4 + 65'(g5); wire v5 = (|g5);
logic [64:0] r6, sk6; logic rv6, sv6; wire rdy6 = en[3];
always_ff @(posedge clk) if (!rst_n) begin rv6 <= 0; sv6 <= 0; r6 <= 0; sk6 <= 0; end else begin if (rdy6 || !rv6) begin rv6 <= sv6 || (v5); r6 <= sv6 ? sk6 : w5; sv6 <= 1'b0; end else if ((v5) && !sv6) begin sv6 <= 1'b1; sk6 <= w5; end end
wire [64:0] w6 = r6; wire v6 = rv6;
assign q4 = w4; assign qo = w6; assign vo = v6;
endmodule
