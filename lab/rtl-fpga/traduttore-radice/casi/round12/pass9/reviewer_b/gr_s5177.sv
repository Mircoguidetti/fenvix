//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [4:0] di, output [4:0] q2, output [4:0] q5, output [4:0] q6, output [4:0] qo, output [0:0] vo);
logic [4:0] y1, p1; logic [5:0] sum1; logic z1, ov1, lt1; assign sum1 = {1'b0, di} - {1'b0, p1};
always_comb begin ov1 = (di[4] ^ p1[4]) & (sum1[4] ^ di[4]); lt1 = sum1[5] ^ ov1; unique case (en[2:0]) 3'd0: y1 = sum1[4:0]; 3'd1: y1 = di & p1; 3'd2: y1 = 5'($signed(di) >>> p1[2:0]); 3'd3: y1 = 5'(lt1); 3'd4: y1 = 5'($signed(di) < $signed(p1)); 3'd5: y1 = di << p1[3:0]; 3'd6: y1 = 5'($countones(di)); default: y1 = ~di; endcase z1 = y1 == '0; end
always_ff @(posedge clk) p1 <= di;
wire [4:0] w1 = y1; wire v1 = (z1 ^ lt1);
typedef struct packed { logic last; logic [4:0] data; } pl2_t; pl2_t m2 [5]; logic [2:0] wp2, rp2; logic [3:0] c2; wire full2 = c2 == 5; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[1]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 4 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 4 ? '0 : rp2 + 1'b1; c2 <= c2 + 4'(push2) - 4'(pop2); end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
always_ff @(posedge clk) if (pop2) h2 <= m2[rp2];
wire [4:0] w2 = h2.data ^ {5{h2.last}}; wire v2 = pop2;
logic [2:0] g3, ptr3; wire [2:0] rq3 = {v2, 2'(en ^ w2[3:0])};
always_comb begin g3 = '0; for (int i = 2; i >= 0; i--) if (rq3[i]) g3 = 3'(1) << i; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr3 <= 1; end else begin if (|g3 && en[1]) ptr3 <= {g3[1:0], g3[2]}; end
wire [4:0] w3 = w2 + 5'(g3); wire v3 = (|g3);
logic tg4, tq4; logic [2:0] sy4; logic [4:0] hd4, dd4; logic pu4;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin tg4 <= 0; hd4 <= 0; end else begin if (v3) begin tg4 <= ~tg4; hd4 <= w3; end end
always_ff @(posedge c2 or negedge rst_n) if (!rst_n) begin sy4 <= 0; dd4 <= 0; end else begin sy4 <= {sy4[1:0], tg4}; if (sy4[2] ^ sy4[1]) dd4 <= hd4; end
always_ff @(posedge clk) {pu4, tq4} <= {tq4, sy4[2]};
wire [4:0] w4 = dd4; wire v4 = (pu4 ^ tq4);
logic [9:0] ac5; logic [4:0] mc5; logic [6:0] ct5; wire [5:0] ps5 = ac5[9:5] + (ac5[0] ? mc5 : '0);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ac5 <= 0; mc5 <= 0; ct5 <= 0; end else begin if (ct5 == 0) begin if (v4) begin ct5 <= 5; ac5 <= {5'(0), w4}; mc5 <= w4; end end else begin ct5 <= ct5 - 1; ac5 <= {ps5, ac5[4:1]}; end end
wire [4:0] w5 = ac5[4:0]; wire v5 = (ct5 == 1);
logic [4:0] y6, p6; logic [5:0] sum6; logic z6, ov6, lt6; assign sum6 = {1'b0, w5} + {1'b0, p6};
always_comb begin ov6 = (w5[4] ^ p6[4]) & (sum6[4] ^ w5[4]); lt6 = sum6[5] ^ ov6; unique case (en[2:0]) 3'd0: y6 = sum6[4:0]; 3'd1: y6 = w5 & p6; 3'd2: y6 = 5'($signed(w5) >>> p6[2:0]); 3'd3: y6 = 5'(lt6); 3'd4: y6 = 5'($signed(w5) < $signed(p6)); 3'd5: y6 = w5 << p6[3:0]; 3'd6: y6 = 5'($countones(w5)); default: y6 = ~w5; endcase z6 = y6 == '0; end
always_ff @(posedge clk) p6 <= w5;
wire [4:0] w6 = y6; wire v6 = (z6 ^ lt6);
assign q2 = w2; assign q5 = w5; assign q6 = w6; assign qo = w6; assign vo = v6;
endmodule
