//C l02 clk=2
// 8b10b-like / huffman tables with case in functions returning structs, unique0, priority, nested functions, tasks with output, automatic while loops
package ft; typedef struct packed { logic [3:0] len; logic [7:0] sym; logic ok; } h_t; endpackage
module l02 import ft::*; (input clk, rst_n, input [15:0] w, input iv, output h_t h, output logic [7:0] o, output logic [15:0] sr, output logic [4:0] cons, output logic [3:0] lz, output logic [7:0] pk);
  function automatic h_t dec(input logic [15:0] x); dec = '0; priority casez (x) 16'b0???????????????: dec = '{4'd1, 8'h00, 1'b1}; 16'b10??????????????: dec = '{4'd2, 8'h01, 1'b1}; 16'b110?????????????: dec = '{4'd4, {7'h1, x[12]}, 1'b1}; 16'b1110????????????: dec = '{4'd6, {6'h3, x[11:10]}, 1'b1}; 16'b1111????????????: dec = '{4'd12, x[11:4], x[3:0] != 4'hf}; endcase endfunction
  task automatic two(input logic [15:0] x, output h_t a, b, output logic [4:0] n); a = dec(x); b = dec(x << a.len); n = 5'(a.len) + 5'(b.len); if (n > 16) begin b = '0; n = 5'(a.len); end endtask
  h_t a, b; logic [4:0] n; always_comb two(w, a, b, n);
  function automatic logic [3:0] clz(input logic [15:0] x); logic [3:0] i; i = 0; while (i < 15 && !x[15 - i]) i++; return i; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h <= '0; o <= '0; sr <= '0; cons <= '0; end else if (iv) begin h <= a; o <= b.sym ^ {8{b.ok}}; sr <= sr << n | w >> (16 - n); cons <= n; end
  assign lz = clz(w); always_comb begin pk = '0; unique0 case (1'b1) w[0]: pk = 8'h11; w[1]: pk = 8'h22; w[2] & ~w[1]: pk = 8'h44; endcase if (w[0] & w[1]) pk = 8'hff; end
endmodule
