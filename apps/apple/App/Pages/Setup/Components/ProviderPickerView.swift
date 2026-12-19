import SwiftUI

struct ProviderPickerView: View {
    @CurrentPlatformLayout private var layout

    var body: some View {
        VStack(spacing: AppTheme.Spacing.xxLarge) {
            VStack(spacing: AppTheme.Spacing.large) {
                Image("FreyaLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: logoSize, height: logoSize)
                    .accessibilityHidden(true)

                VStack(spacing: AppTheme.Spacing.xSmall) {
                    Text("Freya Player")
                        .font(.largeTitle.weight(.bold))

                    Text("Connect your server to start watching.")
                        .font(PlatformMetadata.isTV ? .title3 : .body)
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.center)
                }
            }

            if layout.isCompact {
                VStack(spacing: AppTheme.Spacing.medium) {
                    serviceButtons
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: AppTheme.Spacing.xLarge) {
                        serviceButtons
                    }

                    VStack(spacing: AppTheme.Spacing.medium) {
                        serviceButtons
                    }
                }
            }

            NavigationLink(value: AppRoute.about) {
                Label("About", systemImage: "info.circle")
            }
            .buttonStyle(.glass)
        }
        .padding(layout.pageGutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ArtworkLitBackground(url: nil, fallback: .brand))
    }

    private var logoSize: CGFloat {
        if PlatformMetadata.isTV { return 240 }
        return layout.isCompact ? 150 : 200
    }

    private var serviceButtons: some View {
        Group {
            NavigationLink(value: AppRoute.jellyfinSetup) {
                MediaProviderLabel(providerID: .jellyfin, logoSize: serviceLogoSize)
                    .font(PlatformMetadata.sectionTitleFont)
                    .frame(width: serviceButtonWidth, height: serviceButtonHeight)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.roundedRectangle(radius: AppTheme.Radius.large))

            NavigationLink(value: AppRoute.plexSetup) {
                MediaProviderLabel(providerID: .plex, logoSize: serviceLogoSize)
                    .font(PlatformMetadata.sectionTitleFont)
                    .frame(width: serviceButtonWidth, height: serviceButtonHeight)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.roundedRectangle(radius: AppTheme.Radius.large))
        }
    }

    private var serviceButtonWidth: CGFloat {
        layout.isCompact ? 220 : 340
    }

    private var serviceButtonHeight: CGFloat {
        layout.isCompact ? 72 : 120
    }

    private var serviceLogoSize: CGFloat {
        layout.isCompact ? 28 : 40
    }
}
