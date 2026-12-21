include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-adguardhome
PKG_VERSION:=1.0.2
PKG_RELEASE:=1
PKG_MAINTAINER:=DzaWrt
PKG_LICENSE:=MIT

include $(INCLUDE_DIR)/package.mk

define Package/luci-app-adguardhome
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=LuCI AdGuard Home untuk OpenWrt 24.10.8
  DEPENDS:=+luci-base +adguardhome
  PKGARCH:=all
endef

define Package/luci-app-adguardhome/description
  Menu LuCI Services > AdGuard Home untuk OpenWrt 24.10.8:
  Enable/Disable layanan resmi adguardhome, editor YAML
  /etc/adguardhome.yaml, dan Update core lewat opkg.
  Dibuat oleh DzaWrt.
endef

define Build/Compile
endef

define Package/luci-app-adguardhome/install
	$(INSTALL_DIR) $(1)/usr/libexec $(1)/usr/share/luci/menu.d \
		$(1)/usr/share/rpcd/acl.d \
		$(1)/www/luci-static/resources/view/adguardhome
	$(INSTALL_BIN) ./files/root/usr/libexec/adguardhome-luci $(1)/usr/libexec/
	$(INSTALL_DATA) ./files/root/usr/share/luci/menu.d/luci-app-adguardhome.json \
		$(1)/usr/share/luci/menu.d/
	$(INSTALL_DATA) ./files/root/usr/share/rpcd/acl.d/luci-app-adguardhome.json \
		$(1)/usr/share/rpcd/acl.d/
	$(INSTALL_DATA) ./files/htdocs/luci-static/resources/view/adguardhome/main.js \
		$(1)/www/luci-static/resources/view/adguardhome/
endef

define Package/luci-app-adguardhome/postinst
#!/bin/sh
rm -f /tmp/luci-indexcache /tmp/luci-indexcache.* 2>/dev/null
exit 0
endef

$(eval $(call BuildPackage,luci-app-adguardhome))
