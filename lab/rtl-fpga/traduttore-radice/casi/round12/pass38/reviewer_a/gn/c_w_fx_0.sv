//C clk=2
module c_w_fx_0(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output logic [3:0] o0, o1, o2, output logic [7:0] op);
 logic [3:0] t0, t1, s0, s1; logic [3:0] m [4]; logic [3:0] w [2]; typedef struct packed {logic [3:0] u, v;} s_t; s_t p;
 function automatic logic [3:0] f0(input logic [3:0] x); logic [3:0] t [4]; for (int i=0;i<4;i++) t[i] = x + i; t[x[1:0]] = (x == x); return t[x[3:2]]; endfunction
 function automatic logic [3:0] f1(input logic [3:0] x); return 4'd9; endfunction
 function automatic logic [3:0] f2(input logic [3:0] x); f2 = 1; for (int i = 0; i < 4; i++) begin if (x[i]) return f2; f2 += i + 1; end endfunction
 function automatic logic [3:0] f3(input logic [3:0] x); m[x[1:0]] = x; return m[x[3:2]]; endfunction
 initial begin s0 = 0; s1 = 0; end
 always_ff @(posedge clk) begin t0 = a; t1 = b; 
  t0 += f0(s0);
  for (int i = 0; i < 3; i++) begin if (f2((y1 + y1)) == i) break; w <= '{(s0 - b), 4'((t1 - y1) || m[a[1:0]])}; end
  case (4'((t0 | s1) < (s1 ^ t1)) & 3) 0: y1 <= f2(f3(t0)); 1: w <= '{f3(t1), f3(t1)}; 2,3: t0 += f3((m[a[1:0]] | a)); endcase
  s1 = (s0 | t1);
 end
 assign o0 = w[0] ^ w[1]; assign o1 = s0 ^ s1; assign o2 = t0 ^ t1 ^ m[1]; assign op = p;
endmodule
