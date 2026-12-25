//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [4:0] di, output [4:0] q1, output [4:0] q2, output [4:0] q4, output [4:0] q6, output [4:0] qo, output [0:0] vo);
logic [4:0] g1, ptr1; wire [4:0] rq1 = {vi, 4'(en ^ di[3:0])};
always_comb begin logic hit; hit = 0; g1 = '0; for (int i = 0; i < 5; i++) if (rq1[i] && !hit) begin g1[i] = 1'b1; hit = 1'b1; end end
always_ff @(posedge clk) if (!rst_n) begin ptr1 <= 1; end else begin if (|g1 && en[1]) ptr1 <= {g1[3:0], g1[4]}; end
wire [4:0] w1 = di + 5'(g1); wire v1 = (|g1);
typedef struct packed { logic last; logic [4:0] data; } pl2_t; pl2_t m2 [2]; logic [0:0] wp2, rp2; logic [1:0] c2; wire full2 = c2 == 2; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[1]; pl2_t h2;
always_ff @(posedge clk) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 + 1'b1; if (pop2) rp2 <= rp2 + 1'b1; case ({push2, pop2}) 2'b10: c2 <= c2 + 1; 2'b01: c2 <= c2 - 1; default: ; endcase end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
assign h2 = m2[rp2];
wire [4:0] w2 = h2.data ^ {5{h2.last}}; wire v2 = pop2;
logic [4:0] y3, p3; logic [5:0] sum3; logic z3, ov3, lt3; assign sum3 = {1'b0, w2} + {1'b0, p3};
always_comb begin ov3 = (w2[4] ^ p3[4]) & (sum3[4] ^ w2[4]); lt3 = sum3[5] ^ ov3; unique case (en[2:0]) 3'd0: y3 = sum3[4:0]; 3'd1: y3 = w2 & p3; 3'd2: y3 = 5'($signed(w2) >>> p3[2:0]); 3'd3: y3 = 5'(lt3); 3'd4: y3 = 5'($signed(w2) < $signed(p3)); 3'd5: y3 = w2 << p3[3:0]; 3'd6: y3 = 5'($countones(w2)); default: y3 = ~w2; endcase z3 = y3 == '0; end
always_ff @(posedge clk) p3 <= w2;
wire [4:0] w3 = y3; wire v3 = (z3 ^ lt3);
typedef struct packed { logic last; logic [4:0] data; } pl4_t; pl4_t m4 [4]; logic [1:0] wp4, rp4; logic [2:0] c4; wire full4 = c4 == 4; wire push4 = v3 && !full4; wire pop4 = c4 != 0 && en[2]; pl4_t h4;
always_ff @(posedge clk) if (!rst_n) begin wp4 <= 0; rp4 <= 0; c4 <= 0; end else begin if (push4) wp4 <= wp4 + 1'b1; if (pop4) rp4 <= rp4 + 1'b1; if (push4 != pop4) c4 <= push4 ? c4 + 1'd1 : c4 - 1'd1; end
always_ff @(posedge clk) if (push4) m4[wp4] <= '{last: ^w3, data: w3};
always_comb begin h4 = '0; for (int i = 0; i < 4; i++) if (rp4 == i) h4 = m4[i]; end
wire [4:0] w4 = h4.data ^ {5{h4.last}}; wire v4 = pop4;
logic [15:0] cr5; function automatic logic [15:0] nx5(logic [15:0] c, logic [4:0] x); nx5 = c; for (int i = 4; i >= 0; i--) nx5 = {nx5[14:0], 1'b0} ^ ((nx5[15] ^ x[i]) ? 16'hf9ed : 16'h0); endfunction
always_ff @(posedge clk) if (!rst_n) begin cr5 <= '1; end else begin if (v4) cr5 <= nx5(cr5, w4); end
wire [4:0] w5 = w4 ^ 5'(cr5); wire v5 = v4;
logic le6; always_latch if (!clk) le6 = v5 | en[0]; wire gc6 = clk & le6; logic [4:0] gq6; always_ff @(posedge gc6) gq6 <= w5;
wire [4:0] w6 = gq6; wire v6 = en[0];
assign q1 = w1; assign q2 = w2; assign q4 = w4; assign q6 = w6; assign qo = w6; assign vo = v6;
endmodule
