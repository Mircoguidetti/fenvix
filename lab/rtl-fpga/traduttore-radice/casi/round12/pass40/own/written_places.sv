module p1(input logic signed [3:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; if (m >= 0 && m <= 4) x[$unsigned(3'(m))] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module p2(input logic [3:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; if (m <= 4) x[3'(m)] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module p3(input logic [3:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; if (m <= 4) x[$signed(3'(m))] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module p4(input logic [3:0] m, output logic [4:0] y); logic x[5]; always_comb begin x = '{default:0}; if (m <= 3) x[$signed(3'(m))] = 1; end assign y = {x[4],x[3],x[2],x[1],x[0]}; endmodule
module p5(input logic [3:0] m, output logic [7:0] y); logic [7:0] x; always_comb begin x = 0; if (m <= 7) x[$unsigned(3'(m))] = 1; end assign y = x; endmodule
