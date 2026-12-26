// initial / parameters / ordering with functions constant, tables, two copies
package pk; typedef enum logic [2:0] {IDLE=3'd1, RUN, WAIT_=3'd5, DONE} st_e; typedef struct packed { logic v; logic [3:0] id; union packed { logic [7:0] b; logic [1:0][3:0] n; } u; } pkt_t; 
 function automatic pkt_t mk(input logic [3:0] id, input logic [7:0] b); mk = '{v: 1'b1, id: id, u: b}; endfunction endpackage
module fifo import pk::*; #(parameter int D = 5, parameter type T = pkt_t)(input clk, rst_n, input push, pop, input T din, output T dout, output logic full, empty, output logic [$clog2(D+1)-1:0] cnt);
  T mem [D]; logic [$clog2(D)-1:0] w, r;
  assign full = cnt == D; assign empty = cnt == 0; assign dout = mem[r];
  function automatic logic [$clog2(D)-1:0] nxt(input logic [$clog2(D)-1:0] p); return p == D - 1 ? '0 : p + 1'b1; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= '0; r <= '0; cnt <= '0; end else begin
    if (push && !full) begin mem[w] <= din; w <= nxt(w); end
    if (pop && !empty) r <= nxt(r);
    unique case ({push && !full, pop && !empty}) 2'b10: cnt <= cnt + 1; 2'b01: cnt <= cnt - 1; default: ; endcase
  end
endmodule
module t import pk::*; (input clk, rst_n, input [2:0] cmd, input [7:0] d, output logic [12:0] o, output logic [2:0] so, output logic f, e, output logic [2:0] c, output logic [15:0] acc);
  st_e s, n; pkt_t p, q; logic pop;
  fifo #(.D(6)) u(.clk, .rst_n, .push(cmd[0]), .pop, .din(p), .dout(q), .full(f), .empty(e), .cnt(c));
  always_comb begin p = mk(d[3:0], d); n = s; pop = 0;
    case (s) IDLE: if (cmd[1]) n = RUN; RUN: begin pop = !e; if (e) n = WAIT_; end WAIT_: n = cmd[2] ? DONE : WAIT_; DONE: n = IDLE; default: n = IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= IDLE; acc <= 0; end else begin s <= n; if (pop && q.v) acc <= acc + {q.u.n[0], q.u.n[1], q.id, 4'(q.u.b[7:4] ^ q.id)}; end
  assign o = q; assign so = s;
endmodule
