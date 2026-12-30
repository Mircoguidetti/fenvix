module n8 #(parameter int N = 6) (input logic clk, rst_n, input logic [1:0] nx, output logic [15:0] ev); typedef enum {A0, A1, A2, A3} en_t; en_t st;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= A0; ev <= '0; end else begin st <= en_t'(nx);
  ev[st] <= ~ev[st];
 end endmodule
module n8b #(parameter int N = 6) (input logic clk, rst_n, input logic [1:0] nx, output logic [15:0] ev); typedef enum logic [1:0] {A0, A1, A2, A3} en_t; en_t st;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= A0; ev <= '0; end else begin st <= en_t'(nx);
  ev[st] <= ~ev[st];
 end endmodule
module n8c (input logic clk, input logic [3:0][7:0] a, input logic [1:0] md, output logic [9:0] q); logic [9:0] s;
 always_comb begin s = '0; for (int i = 0; i < 4; i++) case (md)
   0: s += a[i];
   1: begin
     if (i[0]) continue;
     s -= a[i]; end
   default: ; endcase end
 always_ff @(posedge clk) q <= s; endmodule
