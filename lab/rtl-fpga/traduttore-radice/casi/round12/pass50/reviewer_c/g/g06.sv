// long always_comb by case of opcodes with x default, casex, cells with 2-state types, tasks that write outputs and registers, static functions with a default argument, `iff`, output with a value in the port
module g06 (input logic clk, rst_n, en, input logic [15:0] ins, input logic [7:0] a, b, output logic [8:0] r = 9'h1, output logic [3:0] f, output int cnt, output byte sb, output bit bz);
  logic [8:0] n; logic wr; shortint acc; typedef enum bit [1:0] {A, B, C = 2'd3} e_t; e_t st;
  function logic [8:0] ad(input logic [7:0] x, y = 8'd1, input logic c = 0); ad = x + y + c; endfunction task tk(input logic [7:0] x, output logic z, output logic [2:0] p); z = x == 0; p = {^x, x[7], |x[3:0]}; endtask
  always_comb begin wr = 1; casex (ins[15:12]) 4'b000x: n = ad(a, b); 4'b001x: n = ad(.x(a), .c(ins[0])); 4'b01xx: n = ad(a, ~b, 1); 4'b100x: n = {1'b0, a & b}; 4'b1x1x: n = a * b; default: begin n = 'x; wr = 0; end endcase end
  always_ff @(posedge clk iff en or negedge rst_n) if (!rst_n) begin r <= 9'h1; f <= '0; acc <= 0; st <= A; end else if (wr) begin logic z; logic [2:0] p; tk(n[7:0], z, p); r <= n; f <= {z, p}; acc <= acc + shortint'(signed'(n[7:0])); case (st) A: st <= B; B: if (z) st <= C; C: st <= A; default: ; endcase end
  always_ff @(posedge clk) begin cnt <= !rst_n ? 0 : cnt + (st == C) - (acc < 0); sb <= byte'(acc >>> 4); bz <= acc % 3 == 0; end endmodule
