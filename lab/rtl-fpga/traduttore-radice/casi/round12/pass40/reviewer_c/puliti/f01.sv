// ring all-reduce: packet segments, credit per neighbour, bf16 adder approximated by integer, chunk counters, two phases
module f01 #(parameter int ID=1, N=4, D=8) (input logic clk, rst_n, start, input logic [15:0] ri, input logic riv, output logic rir, output logic [15:0] ro, output logic rov, input logic ror, output logic done, input logic [2:0] ra, output logic [15:0] rq, input logic lw, input logic [2:0] la, input logic [15:0] ld);
  localparam int C = D/N; typedef enum logic [2:0] {I, RS, AG, F} s_t; s_t s; logic [15:0] g [D]; logic [1:0] stp; logic [$clog2(C):0] tx, rx; logic [1:0] cs, cr;
  assign cs = 2'(ID - stp + (s==AG)); assign cr = cs - 2'd1;
  wire [2:0] ta = {cs, tx[0]}, wa = {cr, rx[0]}; assign rov = (s==RS||s==AG) && tx < C; assign ro = g[ta]; assign rir = (s==RS||s==AG) && rx < C;
  function automatic logic [15:0] sadd(input logic signed [15:0] a, b); logic signed [16:0] t = a + b; return t[16]==t[15] ? t[15:0] : {t[16], {15{~t[16]}}}; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s<=I; stp<=0; tx<=0; rx<=0; done<=0; end else begin done<=0;
    case (s) I: if (start) begin s<=RS; stp<=0; tx<=0; rx<=0; end
     RS, AG: begin if (rov && ror) tx<=tx+1; if (riv && rir) rx<=rx+1; if (tx==C && rx==C) begin tx<=0; rx<=0; if (stp==N-2) begin stp<=0; s <= s==RS ? AG : F; end else stp<=stp+1; end end
     F: begin done<=1; s<=I; end default: s<=I; endcase end
  always_ff @(posedge clk) if (lw && s==I) g[la] <= ld; else if (riv && rir) g[wa] <= s==RS ? sadd(g[wa], ri) : ri;
  assign rq = g[ra];
endmodule
