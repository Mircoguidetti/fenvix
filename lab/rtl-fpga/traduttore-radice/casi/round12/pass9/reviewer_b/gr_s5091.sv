//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [63:0] di, output [63:0] q1, output [63:0] q2, output [63:0] q4, output [63:0] q5, output [63:0] qo, output [0:0] vo);
logic tg1, tq1; logic [2:0] sy1; logic [63:0] hd1, dd1; logic pu1;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin tg1 <= 0; hd1 <= 0; end else begin if (vi) begin tg1 <= ~tg1; hd1 <= di; end end
always_ff @(posedge c2 or negedge rst_n) if (!rst_n) begin sy1 <= 0; dd1 <= 0; end else begin sy1 <= {sy1[1:0], tg1}; if (sy1[2] ^ sy1[1]) dd1 <= hd1; end
always_ff @(posedge clk) {pu1, tq1} <= {tq1, sy1[2]};
wire [63:0] w1 = dd1; wire v1 = (pu1 ^ tq1);
typedef struct packed { logic last; logic [63:0] data; } pl2_t; pl2_t m2 [8]; logic [2:0] wp2, rp2; logic [3:0] c2; wire full2 = c2 == 8; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[3]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 7 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 7 ? '0 : rp2 + 1'b1; case ({push2, pop2}) 2'b10: c2 <= c2 + 1; 2'b01: c2 <= c2 - 1; default: ; endcase end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
always_comb begin h2 = '0; for (int i = 0; i < 8; i++) if (rp2 == i) h2 = m2[i]; end
wire [63:0] w2 = h2.data ^ {64{h2.last}}; wire v2 = pop2;
logic [15:0] cr3; function automatic logic [15:0] nx3(logic [15:0] c, logic [63:0] x); nx3 = c; for (int i = 63; i >= 0; i--) nx3 = {nx3[14:0], 1'b0} ^ ((nx3[15] ^ x[i]) ? 16'hece5 : 16'h0); endfunction
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cr3 <= '1; end else begin if (v2) cr3 <= nx3(cr3, w2); end
wire [63:0] w3 = w2 ^ 64'(cr3); wire v3 = v2;
logic [127:0] ac4; logic [63:0] mc4; logic [6:0] ct4; wire [64:0] ps4 = ac4[127:64] + (ac4[0] ? mc4 : '0);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ac4 <= 0; mc4 <= 0; ct4 <= 0; end else begin if (ct4 == 0) begin if (v3) begin ct4 <= 64; ac4 <= {64'(0), w3}; mc4 <= w3; end end else begin ct4 <= ct4 - 1; ac4 <= {ps4, ac4[63:1]}; end end
wire [63:0] w4 = ac4[63:0]; wire v4 = (ct4 == 1);
logic [63:0] y5, p5; logic [64:0] sum5; logic z5, ov5, lt5; assign sum5 = {1'b0, w4} + {1'b0, p5};
always_comb begin ov5 = (w4[63] ^ p5[63]) & (sum5[63] ^ w4[63]); lt5 = sum5[64] ^ ov5; unique case (en[2:0]) 3'd0: y5 = sum5[63:0]; 3'd1: y5 = w4 & p5; 3'd2: y5 = 64'($signed(w4) >>> p5[2:0]); 3'd3: y5 = 64'(lt5); 3'd4: y5 = 64'($signed(w4) < $signed(p5)); 3'd5: y5 = w4 << p5[3:0]; 3'd6: y5 = 64'($countones(w4)); default: y5 = ~w4; endcase z5 = y5 == '0; end
always_ff @(posedge clk) p5 <= w4;
wire [63:0] w5 = y5; wire v5 = (z5 ^ lt5);
logic [63:0] r6, sk6; logic rv6, sv6; wire rdy6 = en[0];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv6 <= 0; sv6 <= 0; r6 <= 0; sk6 <= 0; end else begin if (rdy6 || !rv6) begin rv6 <= sv6 || (v5); r6 <= sv6 ? sk6 : w5; sv6 <= 1'b0; end else if ((v5) && !sv6) begin sv6 <= 1'b1; sk6 <= w5; end end
wire [63:0] w6 = r6; wire v6 = rv6;
assign q1 = w1; assign q2 = w2; assign q4 = w4; assign q5 = w5; assign qo = w6; assign vo = v6;
endmodule
