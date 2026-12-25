//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [64:0] di, output [64:0] q3, output [64:0] q4, output [64:0] qo, output [0:0] vo);
logic [15:0] cr1; function automatic logic [15:0] nx1(logic [15:0] c, logic [64:0] x); nx1 = c; for (int i = 64; i >= 0; i--) nx1 = {nx1[14:0], 1'b0} ^ ((nx1[15] ^ x[i]) ? 16'hce6f : 16'h0); endfunction
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cr1 <= '1; end else begin if (vi) cr1 <= nx1(cr1, di); end
wire [64:0] w1 = di ^ 65'(cr1); wire v1 = vi;
typedef struct packed { logic last; logic [64:0] data; } pl2_t; pl2_t m2 [5]; logic [2:0] wp2, rp2; logic [3:0] c2; wire full2 = c2 == 5; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[0]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 4 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 4 ? '0 : rp2 + 1'b1; if (push2 != pop2) c2 <= push2 ? c2 + 1'd1 : c2 - 1'd1; end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
always_ff @(posedge clk) if (pop2) h2 <= m2[rp2];
wire [64:0] w2 = h2.data ^ {65{h2.last}}; wire v2 = pop2;
logic [64:0] r3, sk3; logic rv3, sv3; wire rdy3 = en[3];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv3 <= 0; sv3 <= 0; r3 <= 0; sk3 <= 0; end else begin if (rdy3 || !rv3) begin rv3 <= sv3 || (v2); r3 <= sv3 ? sk3 : w2; sv3 <= 1'b0; end else if ((v2) && !sv3) begin sv3 <= 1'b1; sk3 <= w2; end end
wire [64:0] w3 = r3; wire v3 = rv3;
typedef enum logic [4:0] { IDLE4 = 5'd1, LOAD4 = 5'd2, RUN4 = 5'd4, DONE4 = 5'd8, ERR4 = 5'd16 } st4_t; st4_t s4, ns4; logic [3:0] t4; logic [64:0] a4; logic bz4;
always_comb begin ns4 = s4; bz4 = 1'b1; case (s4) IDLE4: begin bz4 = 1'b0; if (t4 == 10) ns4 = RUN4; else if (t4[0]) ns4 = IDLE4; end LOAD4: begin if (t4 == 9) ns4 = LOAD4; end RUN4: begin if (en[2]) ns4 = ERR4; else if (t4[2]) ns4 = RUN4; end DONE4: begin if (w3[0]) ns4 = IDLE4; end ERR4: begin if (v3) ns4 = RUN4; end default: ns4 = IDLE4; endcase end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s4 <= IDLE4; t4 <= 0; a4 <= 0; end else begin s4 <= ns4; t4 <= s4 != ns4 ? '0 : t4 + 1'b1; if (s4 == LOAD4) a4 <= w3; else if (s4 inside {RUN4, ERR4}) a4 <= {a4[63:0], ^a4}; end
wire [64:0] w4 = a4; wire v4 = !bz4;
logic [64:0] pd5 [0:2]; logic [2:0] pv5;
for (genvar i = 0; i < 3; i++) begin : pp5 if (i == 0) begin always_ff @(posedge clk) begin pd5[0] <= w4; pv5[0] <= v4; end end else begin always_ff @(posedge clk) begin if (pv5[i-1]) pd5[i] <= pd5[i-1] ^ 65'(i); pv5[i] <= pv5[i-1]; end end end
wire [64:0] w5 = pd5[2]; wire v5 = pv5[2];
assign q3 = w3; assign q4 = w4; assign qo = w5; assign vo = v5;
endmodule
