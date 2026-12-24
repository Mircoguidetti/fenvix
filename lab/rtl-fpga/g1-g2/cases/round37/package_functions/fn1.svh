`ifndef FN1_SVH
`define FN1_SVH
function automatic logic [7:0] f1(input logic [3:0] a);
  casez (a) 4'b1???: return `KK; default: return 8'd0; endcase
endfunction
`endif
