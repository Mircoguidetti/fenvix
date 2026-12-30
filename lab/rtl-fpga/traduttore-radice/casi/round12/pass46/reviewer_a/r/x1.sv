package pk; typedef enum logic [1:0] {IDLE, LOAD, RUN, DRAIN} st_e; typedef struct packed {logic v; logic last; logic [3:0] id; logic signed [15:0] d;} beat_t;
 typedef union packed {logic [31:0] w; logic [3:0][7:0] b; struct packed {logic signed [15:0] hi, lo;} h;} word_u;
 function automatic logic signed [15:0] sat(input logic signed [39:0] x, input logic [4:0] sh); logic signed [39:0] r; r = (x + (40'sd1 <<< sh >>> 1)) >>> sh; if (r > 40'sd32767) return 16'sh7fff; if (r < -40'sd32768) return 16'sh8000; return r[15:0]; endfunction
endpackage
interface st_if #(parameter type T = logic); logic valid, ready; T data; modport src(output valid, data, input ready); modport dst(input valid, data, output ready); endinterface
module skid import pk::*; (input clk, rst_n, st_if.dst i, st_if.src o);
 beat_t b; logic f; assign i.ready = !f; assign o.valid = f | i.valid; assign o.data = f ? b : i.data;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin f <= 0; b <= '0; end else if (f ? o.ready : (i.valid & !o.ready)) begin f <= !f; b <= i.data; end
endmodule
module pe import pk::*; #(parameter int ACC = 40)(input clk, rst_n, clr, input signed [15:0] a, input signed [7:0] w, input en, output logic signed [ACC-1:0] acc, output logic signed [15:0] ao);
 logic signed [23:0] p; logic e1, c1;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {p, e1, c1, acc, ao} <= '0; else begin p <= a * w; e1 <= en; c1 <= clr; ao <= a; if (e1) acc <= (c1 ? '0 : acc) + ACC'(p); else if (c1) acc <= '0; end
endmodule
module x1 import pk::*; #(parameter N = 4)(input clk, rst_n, input v, l, input [3:0] id, input signed [15:0] d, input [N-1:0][7:0] w, input [4:0] sh, input rdy, output logic rv, output logic ov, output beat_t od, output logic [N-1:0][15:0] res, output word_u uo, output st_e st);
 st_if #(.T(beat_t)) s [3](); assign s[0].valid = v; assign s[0].data = '{v: v, last: l, id: id, d: d}; assign rv = s[0].ready; assign ov = s[2].valid; assign od = s[2].data; assign s[2].ready = rdy;
 for (genvar g = 0; g < 2; g++) begin : sk skid u(.clk, .rst_n, .i(s[g]), .o(s[g+1])); end
 logic signed [15:0] ch [N+1]; logic signed [39:0] acc [N]; assign ch[0] = od.d; wire go = ov & rdy;
 for (genvar g = 0; g < N; g++) begin : col pe u(.clk, .rst_n, .clr(st == IDLE), .a(ch[g]), .w(w[g]), .en(go), .acc(acc[g]), .ao(ch[g+1])); assign res[g] = sat(acc[g], sh); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) st <= IDLE; else unique case (st) IDLE: if (v) st <= LOAD; LOAD: st <= st.next(); RUN: if (go && od.last) st <= DRAIN; DRAIN: if (!ov) st <= IDLE; endcase
 always_comb begin uo.w = '0; foreach (uo.b[i]) uo.b[i] = res[i % N][7:0] ^ 8'(i); uo.h.hi += uo.h.lo; end
endmodule
