//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [23:0] di, output [23:0] q3, output [23:0] q4, output [23:0] qo, output [0:0] vo);
typedef struct packed { logic last; logic [23:0] data; } pl1_t; pl1_t m1 [4]; logic [1:0] wp1, rp1; logic [2:0] c1; wire full1 = c1 == 4; wire push1 = vi && !full1; wire pop1 = c1 != 0 && en[3]; pl1_t h1;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp1 <= 0; rp1 <= 0; c1 <= 0; end else begin if (push1) wp1 <= wp1 == 3 ? '0 : wp1 + 1'b1; if (pop1) rp1 <= rp1 == 3 ? '0 : rp1 + 1'b1; if (push1 != pop1) c1 <= push1 ? c1 + 1'd1 : c1 - 1'd1; end
always_ff @(posedge clk) if (push1) m1[wp1] <= '{last: ^di, data: di};
always_comb begin h1 = '0; for (int i = 0; i < 4; i++) if (rp1 == i) h1 = m1[i]; end
wire [23:0] w1 = h1.data ^ {24{h1.last}}; wire v1 = pop1;
typedef struct packed { logic last; logic [23:0] data; } pl2_t; pl2_t m2 [3]; logic [1:0] wp2, rp2; logic [2:0] c2; wire full2 = c2 == 3; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[1]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 2 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 2 ? '0 : rp2 + 1'b1; if (push2 != pop2) c2 <= push2 ? c2 + 1'd1 : c2 - 1'd1; end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
assign h2 = m2[rp2];
wire [23:0] w2 = h2.data ^ {24{h2.last}}; wire v2 = pop2;
logic [15:0] cr3; function automatic logic [15:0] nx3(logic [15:0] c, logic [23:0] x); nx3 = c; for (int i = 23; i >= 0; i--) nx3 = {nx3[14:0], 1'b0} ^ ((nx3[15] ^ x[i]) ? 16'h862f : 16'h0); endfunction
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cr3 <= '1; end else begin if (v2) cr3 <= nx3(cr3, w2); end
wire [23:0] w3 = w2 ^ 24'(cr3); wire v3 = v2;
logic tg4, tq4; logic [2:0] sy4; logic [23:0] hd4, dd4; logic pu4;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin tg4 <= 0; hd4 <= 0; end else begin if (v3) begin tg4 <= ~tg4; hd4 <= w3; end end
always_ff @(posedge c2 or negedge rst_n) if (!rst_n) begin sy4 <= 0; dd4 <= 0; end else begin sy4 <= {sy4[1:0], tg4}; if (sy4[2] ^ sy4[1]) dd4 <= hd4; end
always_ff @(posedge clk) {pu4, tq4} <= {tq4, sy4[2]};
wire [23:0] w4 = dd4; wire v4 = (pu4 ^ tq4);
logic [23:0] r5, sk5; logic rv5, sv5; wire rdy5 = en[2];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv5 <= 0; sv5 <= 0; r5 <= 0; sk5 <= 0; end else begin if (rdy5 || !rv5) begin rv5 <= sv5 || (v4); r5 <= sv5 ? sk5 : w4; sv5 <= 1'b0; end else if ((v4) && !sv5) begin sv5 <= 1'b1; sk5 <= w4; end end
wire [23:0] w5 = r5; wire v5 = rv5;
typedef struct packed { logic last; logic [23:0] data; } pl6_t; pl6_t m6 [3]; logic [1:0] wp6, rp6; logic [2:0] c6; wire full6 = c6 == 3; wire push6 = v5 && !full6; wire pop6 = c6 != 0 && en[0]; pl6_t h6;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp6 <= 0; rp6 <= 0; c6 <= 0; end else begin if (push6) wp6 <= wp6 == 2 ? '0 : wp6 + 1'b1; if (pop6) rp6 <= rp6 == 2 ? '0 : rp6 + 1'b1; c6 <= c6 + 3'(push6) - 3'(pop6); end
always_ff @(posedge clk) if (push6) m6[wp6] <= '{last: ^w5, data: w5};
always_ff @(posedge clk) if (pop6) h6 <= m6[rp6];
wire [23:0] w6 = h6.data ^ {24{h6.last}}; wire v6 = pop6;
assign q3 = w3; assign q4 = w4; assign qo = w6; assign vo = v6;
endmodule
