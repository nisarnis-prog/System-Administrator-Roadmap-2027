# Lab architecture

Prepared by Nisar Muhammad

~~~text
                      Isolated virtual router
          ┌──────────────┼──────────────┬──────────────┐
Clients .20          Servers .10      Admin .30      Recovery .40
Windows client       DC, file, Linux  Admin VM       Backup target
~~~

Use the 10.77.x.0/24 subnets shown above. Point domain clients to 10.77.10.10 for DNS. Relay DHCP to the server network if the router and DHCP design require it. Give recovery separate access controls and test independent restores. Keep the optional cloud branch in a disposable tenant.
