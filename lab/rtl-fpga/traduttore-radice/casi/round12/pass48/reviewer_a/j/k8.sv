// a function that looks again at `full` where it is known already: common in code written to be safe
module t(input logic full, push, input logic [7:0] w, output logic [7:0] y);
  function automatic logic [7:0] nx(input logic full, push, input logic [7:0] w);
    nx = w;
    if (push && !full) begin
      nx = w + 1;
      if (full) return w;
      if (nx == 8'd200) nx = 0;
    end
    nx = nx ^ (nx >> 1);
  endfunction
  assign y = nx(full, push, w);
endmodule
