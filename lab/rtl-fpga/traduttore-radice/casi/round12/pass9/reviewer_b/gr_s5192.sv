//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [32:0] di, output [32:0] q2, output [32:0] q4, output [32:0] qo, output [0:0] vo);
logic [32:0] y1, p1; logic [33:0] sum1; logic z1, ov1, lt1; assign sum1 = {1'b0, di} - {1'b0, p1};
always_comb begin ov1 = (di[32] ^ p1[32]) & (sum1[32] ^ di[32]); lt1 = sum1[33] ^ ov1; unique case (en[2:0]) 3'd0: y1 = sum1[32:0]; 3'd1: y1 = di & p1; 3'd2: y1 = 33'($signed(di) >>> p1[2:0]); 3'd3: y1 = 33'(lt1); 3'd4: y1 = 33'($signed(di) < $signed(p1)); 3'd5: y1 = di << p1[3:0]; 3'd6: y1 = 33'($countones(di)); default: y1 = ~di; endcase z1 = y1 == '0; end
always_ff @(posedge clk) p1 <= di;
wire [32:0] w1 = y1; wire v1 = (z1 ^ lt1);
typedef struct packed { logic last; logic [32:0] data; } pl2_t; pl2_t m2 [5]; logic [2:0] wp2, rp2; logic [3:0] c2; wire full2 = c2 == 5; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[1]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 4 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 4 ? '0 : rp2 + 1'b1; if (push2 != pop2) c2 <= push2 ? c2 + 1'd1 : c2 - 1'd1; end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
assign h2 = m2[rp2];
wire [32:0] w2 = h2.data ^ {33{h2.last}}; wire v2 = pop2;
logic [32:0] x3 [8]; wire [2:0] wa3 = w2[2:0] ^ 3'(en); logic [2:0] ra3; always_ff @(posedge clk) ra3 <= wa3 + 1'b1;
for (genvar i = 0; i < 8; i++) begin : rg3 always_ff @(posedge clk) if (v2 && wa3 == i) x3[i] <= w2 + i; end
wire [32:0] w3 = (ra3 == wa3 && v2 ? w2 : x3[ra3]); wire v3 = v2;
typedef struct packed { logic last; logic [32:0] data; } pl4_t; pl4_t m4 [5]; logic [2:0] wp4, rp4; logic [3:0] c4; wire full4 = c4 == 5; wire push4 = v3 && !full4; wire pop4 = c4 != 0 && en[3]; pl4_t h4;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp4 <= 0; rp4 <= 0; c4 <= 0; end else begin if (push4) wp4 <= wp4 == 4 ? '0 : wp4 + 1'b1; if (pop4) rp4 <= rp4 == 4 ? '0 : rp4 + 1'b1; if (push4 != pop4) c4 <= push4 ? c4 + 1'd1 : c4 - 1'd1; end
always_ff @(posedge clk) if (push4) m4[wp4] <= '{last: ^w3, data: w3};
always_ff @(posedge clk) if (pop4) h4 <= m4[rp4];
wire [32:0] w4 = h4.data ^ {33{h4.last}}; wire v4 = pop4;
assign q2 = w2; assign q4 = w4; assign qo = w4; assign vo = v4;
endmodule
