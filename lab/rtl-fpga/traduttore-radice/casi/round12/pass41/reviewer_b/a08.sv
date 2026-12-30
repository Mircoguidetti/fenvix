// tasks writing arrays through outputs, do/while, casez, unique inside, return in the middle, both = and local arrays
module a08(input logic clk, input logic [15:0] v, input logic [3:0] k, output logic [15:0] srt, output logic [4:0] n, output logic [7:0] w);
  function automatic void swap(inout logic [3:0] a, inout logic [3:0] b); logic [3:0] t; if (a > b) begin t = a; a = b; b = t; end endfunction
  task automatic put(input int idx, input logic [3:0] x, output logic [3:0] y [4]); y = '{default: 4'h9}; if (idx < 2) begin y[idx] = x; return; end y[3] = ~x; endtask
  logic [3:0] e[4]; logic [3:0] y[4]; 
  always_comb begin int c; for (int i=0;i<4;i++) e[i] = v[4*i +: 4]; for (int i=0;i<3;i++) for (int j=0;j<3-i;j++) swap(e[j], e[j+1]); srt = {e[3],e[2],e[1],e[0]};
    c = 0; do begin if (v[c]) break; c++; end while (c < 16); n = 5'(c); put(int'(k[1:0]), e[k[3:2]], y); 
    unique casez (k) 4'b1???: w = {y[0],y[1]}; 4'b01??: w = {y[2],y[3]}; 4'b001?: w = {e[y[0][1:0]], y[k[1:0]]}; default: w = 8'h3c; endcase end
endmodule
