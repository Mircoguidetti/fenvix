module x09(input logic clk, input logic [7:0] a, output logic [7:0] y); localparam logic [7:0] T [256] = f(); typedef logic [7:0] tt [256]; function automatic tt f(); for (int i=0;i<256;i++) f[i] = 8'((i*7)^(i>>3)); endfunction assign y = T[a];
endmodule
