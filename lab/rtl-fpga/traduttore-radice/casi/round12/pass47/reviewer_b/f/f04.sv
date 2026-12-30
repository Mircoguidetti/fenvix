// two resets, partial resets, registers that share a process, enum fsm with next, output registers, one hot case(1'b1)
module f04 (input clk, por_n, srst, input [7:0] d, input go, stop, output reg [2:0] state_oh, output reg [7:0] tmr, sh, output reg busy, done, output [1:0] nx);
  typedef enum bit [1:0] {A, B, C, Z = 3} s_e; s_e s, n; assign nx = n;
  always_comb begin n = s; unique0 case (s) A: if (go) n = s.next(); B: if (tmr == 0) n = s.next(); C: n = stop ? s.first() : s.prev(); endcase end
  always_ff @(posedge clk iff !stop or negedge por_n) if (!por_n) s <= A; else if (srst) s <= A; else s <= n;
  always_ff @(posedge clk or negedge por_n) begin if (!por_n) begin tmr <= 8'hff; busy <= 0; end else begin sh <= {sh[6:0], d[0]}; if (srst) tmr <= 8'h0f; else if (n == B && s != B) tmr <= d; else if (s == B) tmr <= tmr - |tmr; busy <= n != A; end end
  always @(posedge clk) begin done <= 0; (* parallel_case *) case (1'b1) state_oh[0]: if (go) state_oh <= 3'b010; state_oh[1]: if (stop) state_oh <= 3'b100; state_oh[2]: begin state_oh <= 3'b001; done <= 1; end default: state_oh <= 3'b001; endcase if (srst) state_oh <= 1; end
endmodule
