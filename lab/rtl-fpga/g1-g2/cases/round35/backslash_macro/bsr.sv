`include "bs.vh"
`undef LOG
`define LOG(m) if (1) $display("bench %s\n", m);
