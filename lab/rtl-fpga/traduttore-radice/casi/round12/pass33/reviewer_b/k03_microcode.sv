// microcoded sequencer: control store of 2048 words of 24 bits, loadable
module t(input clk, rst, input ld, input [10:0] la, input [23:0] lw, input [7:0] st, input [15:0] din, output logic [15:0] acc, output logic [10:0] upc, output logic ack);
  logic [23:0] cs [2048]; typedef struct packed { logic [3:0] alu; logic [2:0] cond; logic call, ret, io; logic [2:0] src; logic [10:0] nxt; } u_t; u_t u; logic [10:0] sk [4]; logic [1:0] sp; logic c; logic [15:0] b;
  assign u = cs[upc]; assign ack = u.io && u.cond == 3'd6 && u.alu == 4'hd;
  always_comb begin case (u.src) 0: b = din; 1: b = acc; 2: b = {5'd0, u.nxt}; 3: b = {8'd0, st}; 4: b = 16'hffff; default: b = 0; endcase case (u.cond) 0: c = 0; 1: c = 1; 2: c = acc == 0; 3: c = acc[15]; 4: c = st[0]; 5: c = b > acc; 6: c = st == 8'h5a; 7: c = &acc; endcase end
  always_ff @(posedge clk) begin if (ld) cs[la] <= lw; if (rst) begin upc <= 0; sp <= 0; acc <= 0; end else begin
    if (u.call && u.ret) upc <= 11'h7ff; else if (u.call) begin sk[sp] <= upc + 1; sp <= sp + 1; upc <= u.nxt; end else if (u.ret) begin upc <= sk[sp - 2'd1]; sp <= sp - 1; end else upc <= c ? u.nxt : upc + 1;
    case (u.alu) 1: acc <= b; 2: acc <= acc + b; 3: acc <= acc - b; 4: acc <= acc & b; 5: acc <= acc | b; 6: acc <= acc ^ b; 7: acc <= acc << 1; 8: acc <= {acc[0], acc[15:1]}; 9: acc <= ~acc; 10: acc <= {acc[7:0], acc[15:8]}; 11: acc <= acc * b[7:0]; default: ; endcase end end
endmodule
