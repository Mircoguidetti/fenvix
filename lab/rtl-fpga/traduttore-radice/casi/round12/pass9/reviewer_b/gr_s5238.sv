//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [63:0] di, output [63:0] q2, output [63:0] q6, output [63:0] qo, output [0:0] vo);
typedef enum logic [4:0] { IDLE1 = 5'd1, LOAD1 = 5'd2, RUN1 = 5'd4, DONE1 = 5'd8 } st1_t; st1_t s1, ns1; logic [3:0] t1; logic [63:0] a1; logic bz1;
always_comb begin ns1 = s1; bz1 = 1'b1; case (s1) IDLE1: begin bz1 = 1'b0; if (en[0]) ns1 = RUN1; else if (t1[0]) ns1 = LOAD1; end LOAD1: begin if (di[0]) ns1 = DONE1; end RUN1: begin if (vi) ns1 = RUN1; end DONE1: begin if (di[4]) ns1 = RUN1; end default: ns1 = IDLE1; endcase end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s1 <= IDLE1; t1 <= 0; a1 <= 0; end else begin s1 <= ns1; t1 <= s1 != ns1 ? '0 : t1 + 1'b1; if (s1 == LOAD1) a1 <= di; else if (s1 inside {RUN1, DONE1}) a1 <= {a1[62:0], ^a1}; end
wire [63:0] w1 = a1; wire v1 = !bz1;
typedef struct packed { logic last; logic [63:0] data; } pl2_t; pl2_t m2 [2]; logic [0:0] wp2, rp2; logic [1:0] c2; wire full2 = c2 == 2; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[0]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 1 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 1 ? '0 : rp2 + 1'b1; c2 <= c2 + 2'(push2) - 2'(pop2); end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
always_comb begin h2 = '0; for (int i = 0; i < 2; i++) if (rp2 == i) h2 = m2[i]; end
wire [63:0] w2 = h2.data ^ {64{h2.last}}; wire v2 = pop2;
logic [15:0] cr3; function automatic logic [15:0] nx3(logic [15:0] c, logic [63:0] x); nx3 = c; for (int i = 63; i >= 0; i--) nx3 = {nx3[14:0], 1'b0} ^ ((nx3[15] ^ x[i]) ? 16'hb557 : 16'h0); endfunction
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cr3 <= '1; end else begin if (v2) cr3 <= nx3(cr3, w2); end
wire [63:0] w3 = w2 ^ 64'(cr3); wire v3 = v2;
typedef struct packed { logic last; logic [63:0] data; } pl4_t; pl4_t m4 [3]; logic [1:0] wp4, rp4; logic [2:0] c4; wire full4 = c4 == 3; wire push4 = v3 && !full4; wire pop4 = c4 != 0 && en[0]; pl4_t h4;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp4 <= 0; rp4 <= 0; c4 <= 0; end else begin if (push4) wp4 <= wp4 == 2 ? '0 : wp4 + 1'b1; if (pop4) rp4 <= rp4 == 2 ? '0 : rp4 + 1'b1; c4 <= c4 + 3'(push4) - 3'(pop4); end
always_ff @(posedge clk) if (push4) m4[wp4] <= '{last: ^w3, data: w3};
always_comb begin h4 = '0; for (int i = 0; i < 3; i++) if (rp4 == i) h4 = m4[i]; end
wire [63:0] w4 = h4.data ^ {64{h4.last}}; wire v4 = pop4;
logic [63:0] x5 [4]; wire [1:0] wa5 = w4[1:0] ^ 2'(en); logic [1:0] ra5; always_ff @(posedge clk) ra5 <= wa5 + 1'b1;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < 4; i++) x5[i] <= '0; end else begin if (v4 && wa5 != 0) x5[wa5] <= w4; end
wire [63:0] w5 = (ra5 == wa5 && v4 ? w4 : x5[ra5]); wire v5 = v4;
logic [127:0] ac6; logic [63:0] mc6; logic [6:0] ct6; wire [64:0] ps6 = ac6[127:64] + (ac6[0] ? mc6 : '0);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ac6 <= 0; mc6 <= 0; ct6 <= 0; end else begin if (ct6 == 0) begin if (v5) begin ct6 <= 64; ac6 <= {64'(0), w5}; mc6 <= w5; end end else begin ct6 <= ct6 - 1; ac6 <= {ps6, ac6[63:1]}; end end
wire [63:0] w6 = ac6[63:0]; wire v6 = (ct6 == 1);
assign q2 = w2; assign q6 = w6; assign qo = w6; assign vo = v6;
endmodule
