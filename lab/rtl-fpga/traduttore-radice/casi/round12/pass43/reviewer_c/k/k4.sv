module k4 #(parameter int N = 5) (input logic clk, rst_n, input logic inc, dec, input logic [$clog2(N)-1:0] ld, input logic l, output logic [$clog2(N)-1:0] p, output logic [N-1:0] oh, output logic e, output logic [2:0] st);
 typedef enum logic [2:0] {A = 3'd1, B, C = 3'd5, D} s_e; s_e s, n;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else if (l) p <= ld; else unique case ({inc, dec}) 2'b10: p <= p == N-1 ? 0 : p + 1; 2'b01: p <= p == 0 ? N-1 : p - 1; 2'b00, 2'b11: p <= p; endcase
 always_comb begin oh = '0; oh[p] = 1'b1; end assign e = oh[ld];
 always_comb begin n = s; case (s) A: if (inc) n = B; B: n = dec ? C : A; C: n = s_e'(s + 1'b1); D: n = s.first(); endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= A; else s <= n; assign st = s;
endmodule
