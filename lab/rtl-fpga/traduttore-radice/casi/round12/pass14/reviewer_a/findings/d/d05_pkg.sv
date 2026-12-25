package p; typedef struct packed {logic [2:0] op; logic signed [4:0] im;} i_t; function automatic logic signed [7:0] ex(i_t i); return i.op[0] ? 8'(i.im) : -8'(i.im); endfunction endpackage
module t import p::*; (input clk, input i_t d, output logic signed [7:0] o); always_ff @(posedge clk) o <= ex(d) >>> d.op[2:1]; endmodule
